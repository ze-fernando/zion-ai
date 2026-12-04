#!/bin/sh

set -eu

repository_dir=$(cd "$(dirname "$0")" && pwd -P)
skills_manifest="$repository_dir/skills.txt"
pi_dir=${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}
claude_dir="$HOME/.claude"
zion_share="$HOME/.local/share/zion"
impeccable_repository=https://github.com/pbakaus/impeccable.git
impeccable_commit=160d91b474822861cdc0613f3d5d65738c2d97ac
impeccable_dir="$zion_share/impeccable"
subagents_repository=https://github.com/ze-fernando/zion-subagents.git
subagents_commit=19cedd24801e0b4bc40590db428f16d227e555fd
subagents_dir="$zion_share/zion-subagents"
tab=$(printf '\t')

mode=
with_claude=no
assume_yes=no

print_usage() {
  printf '%s\n' 'Uso: sh setup.sh --list [--claude]' \
    '     sh setup.sh --install [--claude] [--yes]' \
    '     sh setup.sh --backup [--yes]'
}

removal_paths() {
  printf '%s\n' \
    "$HOME/.local/share/ai-forge" \
    "$HOME/.local/bin/forge" \
    "$HOME/.local/share/ai-docs" \
    "$HOME/.local/state/ai-docs" \
    "$HOME/.opencode" \
    "$HOME/.config/opencode" \
    "$HOME/.local/share/opencode" \
    "$HOME/.local/state/opencode" \
    "$HOME/.cache/opencode"
  if [ -L "$HOME/.ai-docs" ]; then printf '%s\n' "$HOME/.ai-docs"; fi
}

is_preserved_skill() {
  case "$1" in
    .*|ai-memory-*|herdr-board) return 0 ;;
    *) return 1 ;;
  esac
}

points_to_ai_docs() {
  [ -L "$1" ] || return 1
  case "$(readlink "$1")" in
    *"/.ai-docs"*|"$repository_dir"*|*"/ai-docs/"*|*"/ai-forge/"*|*"/forge-skills/"*) return 0 ;;
    *) return 1 ;;
  esac
}

skill_directories() {
  printf '%s\n' "$HOME/.agents/skills" "$HOME/.claude/skills" "$HOME/.codex/skills" \
    "$HOME/.gemini/config/skills" "$HOME/.gemini/skills" "$HOME/.omp/agent/skills" "$pi_dir/skills"
}

list_removals() {
  removal_paths | while IFS= read -r path; do
    if [ -e "$path" ] || [ -L "$path" ]; then printf '%s\n' "$path"; fi
  done
  skill_directories | while IFS= read -r directory; do
    [ -d "$directory" ] || continue
    for entry in "$directory"/*; do
      [ -e "$entry" ] || [ -L "$entry" ] || continue
      is_preserved_skill "$(basename "$entry")" || printf '%s\n' "$entry"
    done
  done
  for directory in "$HOME/.claude/agents" "$HOME/.codex/agents" "$pi_dir/agents"; do
    [ -d "$directory" ] || continue
    for entry in "$directory"/*; do
      [ -e "$entry" ] || [ -L "$entry" ] || continue
      case "$(basename "$entry")" in zion-*) printf '%s\n' "$entry"; continue ;; esac
      if points_to_ai_docs "$entry"; then printf '%s\n' "$entry"; fi
    done
  done
  for path in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.gemini/GEMINI.md" "$pi_dir/AGENTS.md" "$pi_dir/extensions/zion-subagents"; do
    if points_to_ai_docs "$path" || { [ -L "$path" ] && case "$(readlink "$path")" in "$zion_share"*) true ;; *) false ;; esac; }; then
      printf '%s\n' "$path"
    fi
  done
}

emit_link() {
  printf '%s\t%s\n' "$1" "$2"
}

list_links() {
  while IFS= read -r skill; do
    [ -n "$skill" ] || continue
    emit_link "$pi_dir/skills/$skill" "$repository_dir/skills/$skill"
    if [ "$with_claude" = yes ]; then emit_link "$claude_dir/skills/$skill" "$repository_dir/skills/$skill"; fi
  done < "$skills_manifest"
  emit_link "$pi_dir/skills/impeccable" "$impeccable_dir/.pi/skills/impeccable"
  emit_link "$pi_dir/AGENTS.md" "$repository_dir/AGENTS.md"
  emit_link "$pi_dir/extensions/zion-subagents" "$subagents_dir"
  for agent in "$repository_dir"/agents/pi/*.md; do
    emit_link "$pi_dir/agents/$(basename "$agent")" "$agent"
  done
  if [ "$with_claude" = yes ]; then
    emit_link "$claude_dir/skills/impeccable" "$impeccable_dir/.claude/skills/impeccable"
    emit_link "$claude_dir/CLAUDE.md" "$repository_dir/AGENTS.md"
    for agent in "$repository_dir"/agents/claude/*.md; do
      emit_link "$claude_dir/agents/$(basename "$agent")" "$agent"
    done
  fi
}

check_skills() {
  while IFS= read -r skill; do
    [ -n "$skill" ] || continue
    [ -f "$repository_dir/skills/$skill/SKILL.md" ] || {
      printf 'Skill listada sem SKILL.md: %s\n' "$skill" >&2
      return 1
    }
  done < "$skills_manifest"
}

print_plan() {
  printf '%s\n' 'Setup zion-ai' "Checkout: $repository_dir" "Pi: $pi_dir"
  if [ "$with_claude" = yes ]; then printf 'Claude Code: %s\n' "$claude_dir"; fi
  printf '\n%s\n' 'Será APAGADO (sem backup):'
  removals=$(list_removals)
  if [ -n "$removals" ]; then printf '%s\n' "$removals" | sed 's/^/  - /'; else printf '%s\n' '  (nada)'; fi
  printf '\n%s\n' 'Preservado: Claude Code, Codex e Pi (programas e configurações), skills ai-memory-* e herdr-board.' 'Arquivos reais no lugar de um link novo são movidos para <arquivo>.backup-<data>.'
  printf '\n%s\n' 'Será clonado:'
  printf '  %s@%s -> %s\n' "$impeccable_repository" "$impeccable_commit" "$impeccable_dir"
  printf '  %s@%s -> %s\n' "$subagents_repository" "$subagents_commit" "$subagents_dir"
  printf '\n%s\n' 'Será linkado:'
  list_links | while IFS="$tab" read -r link target; do printf '  %s -> %s\n' "$link" "$target"; done
  printf '\n%s\n' 'rtk:'
  if command -v rtk >/dev/null 2>&1; then
    printf '%s\n' '  rtk init -g --agent pi --auto-patch'
    if [ "$with_claude" = yes ]; then printf '%s\n' '  rtk init -g --auto-patch'; fi
  else
    printf '%s\n' '  rtk não encontrado no PATH; instale-o e rode o setup de novo para configurá-lo.'
  fi
}

remove_entry() {
  case "$1" in
    "$HOME"/?*) ;;
    *) printf 'Caminho fora da pasta pessoal recusado: %s\n' "$1" >&2; return 1 ;;
  esac
  if [ -L "$1" ] || [ -f "$1" ]; then rm -f "$1"; else rm -rf "$1"; fi
  printf '  apagado: %s\n' "$1"
}

fetch_pinned() {
  repository=$1
  commit=$2
  destination=$3
  if [ ! -d "$destination/.git" ]; then
    rm -rf "$destination"
    mkdir -p "$destination"
    git -C "$destination" init --quiet
    git -C "$destination" remote add origin "$repository"
  fi
  git -C "$destination" fetch --quiet --depth 1 origin "$commit"
  git -C "$destination" checkout --quiet --detach FETCH_HEAD
  printf '  fixado: %s@%s\n' "$destination" "$commit"
}

link_entry() {
  mkdir -p "$(dirname "$1")"
  if [ -L "$1" ]; then
    rm -f "$1"
  elif [ -e "$1" ]; then
    backup_path="$1.backup-$(date +%Y%m%d%H%M%S)"
    mv "$1" "$backup_path"
    printf '  preservado: %s -> %s\n' "$1" "$backup_path"
  fi
  ln -s "$2" "$1"
  printf '  linkado: %s -> %s\n' "$1" "$2"
}

confirm() {
  [ "$assume_yes" = no ] || return 0
  printf '\n%s [s/N] ' "$1"
  read -r answer || answer=
  case "$answer" in
    s|S|sim|Sim|SIM|y|Y|yes) return 0 ;;
  esac
  printf '%s\n' 'Setup cancelado. Nada foi alterado.' >&2
  return 1
}

install() {
  check_skills
  print_plan
  confirm 'Apagar os itens listados e aplicar a instalação?' || return 1
  printf '\n%s\n' 'Limpando:'
  list_removals | while IFS= read -r path; do remove_entry "$path"; done
  printf '\n%s\n' 'Baixando:'
  fetch_pinned "$impeccable_repository" "$impeccable_commit" "$impeccable_dir"
  fetch_pinned "$subagents_repository" "$subagents_commit" "$subagents_dir"
  printf '\n%s\n' 'Linkando:'
  list_links | while IFS="$tab" read -r link target; do link_entry "$link" "$target"; done
  if command -v rtk >/dev/null 2>&1; then
    printf '\n%s\n' 'Configurando rtk:'
    rtk init -g --agent pi --auto-patch
    if [ "$with_claude" = yes ]; then rtk init -g --auto-patch; fi
  fi
  printf '\n%s\n' 'Instalação concluída. Reinicie o Pi (e o Claude Code) para recarregar.'
}

main() {
  for option in "$@"; do
    case "$option" in
      --list|--install|--backup)
        [ -z "$mode" ] || { print_usage >&2; return 2; }
        mode=$option ;;
      --force) mode=--install; assume_yes=yes ;;
      --claude) with_claude=yes ;;
      --yes) assume_yes=yes ;;
      --help|-h) print_usage; return 0 ;;
      *) print_usage >&2; return 2 ;;
    esac
  done
  case "$mode" in
    --list) check_skills; print_plan ;;
    --install) install ;;
    --backup) if [ "$assume_yes" = yes ]; then exec sh "$repository_dir/scripts/aidoc.sh" --backup --yes; else exec sh "$repository_dir/scripts/aidoc.sh" --backup; fi ;;
    *) print_usage >&2; return 2 ;;
  esac
}

main "$@"
