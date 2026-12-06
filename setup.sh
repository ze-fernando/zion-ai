#!/bin/sh

set -eu

repository_dir=$(cd "$(dirname "$0")" && pwd -P)
skills_manifest="$repository_dir/skills.txt"
pi_dir=${PI_CODING_AGENT_DIR:-$HOME/.pi/agent}
claude_dir="$HOME/.claude"
zion_share="$HOME/.local/share/zion"
impeccable_repository=https://github.com/pbakaus/impeccable.git
impeccable_commit=160d91b474822861cdc0613f3d5d65738c2d97ac
subagents_repository=https://github.com/ze-fernando/zion-subagents.git
subagents_commit=19cedd24801e0b4bc40590db428f16d227e555fd
if [ "${ZION_SETUP_TEST:-}" = 1 ]; then
  impeccable_repository=${ZION_IMPECCABLE_REPOSITORY:-$impeccable_repository}
  impeccable_commit=${ZION_IMPECCABLE_COMMIT:-$impeccable_commit}
  subagents_repository=${ZION_SUBAGENTS_REPOSITORY:-$subagents_repository}
  subagents_commit=${ZION_SUBAGENTS_COMMIT:-$subagents_commit}
fi
impeccable_dir="$zion_share/impeccable"
subagents_dir="$zion_share/zion-subagents"
pi_acp_version=0.2.9
pi_acp_package="npm:pi-agy-acp@$pi_acp_version"
tab=$(printf '\t')

mode=
targets=
assume_yes=no

print_usage() {
  printf '%s\n' 'Uso: sh setup.sh --list [alvos...]' \
    '     sh setup.sh --install [alvos...] [--yes]' \
    '     sh setup.sh --backup [--yes]' \
    '' \
    'Alvos (sem alvos, um menu é exibido):' \
    '  full         Pi completo: skills, AGENTS.md, extensão, agentes, rtk e pi-agy-acp' \
    '  claude       skills em ~/.claude/skills' \
    '  codex        skills em ~/.agents/skills' \
    '  agy          skills em ~/.gemini/antigravity/skills' \
    '  opencode     skills em ~/.config/opencode/skills' \
    '  copilot      skills em ~/.copilot/skills' \
    '  claude-full  claude + agentes, CLAUDE.md e rtk' \
    '' \
    'Opções: --claude (= full claude-full), --force (= --install --yes), --yes, --help'
}

has_target() {
  case " $targets " in
    *" $1 "*) return 0 ;;
    *) return 1 ;;
  esac
}

add_target() {
  has_target "$1" || targets="${targets:+$targets }$1"
}

is_known_target() {
  case "$1" in
    full|claude|codex|agy|opencode|copilot|claude-full) return 0 ;;
    *) return 1 ;;
  esac
}

select_targets() {
  printf '%s\n' 'Alvos de instalação:' \
    '  1) full' \
    '  2) claude' \
    '  3) codex' \
    '  4) agy' \
    '  5) opencode' \
    '  6) copilot' \
    '  7) claude-full'
  printf 'Escolha os números separados por espaço: '
  read -r choice || choice=
  set -f
  for number in $choice; do
    case "$number" in
      1) add_target full ;;
      2) add_target claude ;;
      3) add_target codex ;;
      4) add_target agy ;;
      5) add_target opencode ;;
      6) add_target copilot ;;
      7) add_target claude-full ;;
      *) set +f; printf 'Opção inválida: %s\n' "$number" >&2; targets=; return 1 ;;
    esac
  done
  set +f
  [ -n "$targets" ] || { printf '%s\n' 'Nenhum alvo selecionado.' >&2; return 1; }
}

target_skills_dir() {
  case "$1" in
    full) printf '%s\n' "$pi_dir/skills" ;;
    claude|claude-full) printf '%s\n' "$claude_dir/skills" ;;
    codex) printf '%s\n' "$HOME/.agents/skills" ;;
    agy) printf '%s\n' "$HOME/.gemini/antigravity/skills" ;;
    opencode) printf '%s\n' "$HOME/.config/opencode/skills" ;;
    copilot) printf '%s\n' "$HOME/.copilot/skills" ;;
  esac
}

target_impeccable_subdir() {
  case "$1" in
    full) printf '%s\n' '.pi/skills/impeccable' ;;
    claude|claude-full) printf '%s\n' '.claude/skills/impeccable' ;;
    codex) printf '%s\n' '.agents/skills/impeccable' ;;
    agy) printf '%s\n' '.agent/skills/impeccable' ;;
    opencode) printf '%s\n' '.opencode/skills/impeccable' ;;
    copilot) printf '%s\n' '.github/skills/impeccable' ;;
  esac
}

resolve_impeccable() {
  primary=$(target_impeccable_subdir "$1")
  if [ -f "$impeccable_dir/$primary/SKILL.md" ] || [ ! -d "$impeccable_dir/.git" ]; then
    printf '%s\n' "$impeccable_dir/$primary"
    return 0
  fi
  for fallback in .agents/skills/impeccable .claude/skills/impeccable; do
    if [ -f "$impeccable_dir/$fallback/SKILL.md" ]; then
      printf '%s\n' "$impeccable_dir/$fallback"
      return 0
    fi
  done
  printf '%s\n' "$impeccable_dir/$primary"
}

removal_paths() {
  printf '%s\n' \
    "$HOME/.local/share/ai-forge" \
    "$HOME/.local/bin/forge" \
    "$HOME/.local/share/ai-docs" \
    "$HOME/.local/state/ai-docs"
  if [ -L "$HOME/.ai-docs" ]; then printf '%s\n' "$HOME/.ai-docs"; fi
}

is_preserved_skill() {
  case "$1" in
    .*|*.backup-*|ai-memory-*|herdr-board) return 0 ;;
    *) return 1 ;;
  esac
}

points_to_legacy() {
  [ -L "$1" ] || return 1
  case "$(readlink "$1")" in
    *"/.ai-docs"*|*"/ai-docs/"*|*"/ai-forge/"*|*"/forge-skills/"*) return 0 ;;
    *) return 1 ;;
  esac
}

points_to_ai_docs() {
  [ -L "$1" ] || return 1
  points_to_legacy "$1" && return 0
  case "$(readlink "$1")" in
    "$repository_dir"|"$repository_dir"/*) return 0 ;;
    *) return 1 ;;
  esac
}

points_to_zion_share() {
  [ -L "$1" ] || return 1
  case "$(readlink "$1")" in
    "$zion_share"|"$zion_share"/*) return 0 ;;
    *) return 1 ;;
  esac
}

list_agent_removals() {
  [ -d "$1" ] || return 0
  for entry in "$1"/*; do
    [ -e "$entry" ] || [ -L "$entry" ] || continue
    case "$(basename "$entry")" in zion-*) printf '%s\n' "$entry"; continue ;; esac
    if points_to_ai_docs "$entry"; then printf '%s\n' "$entry"; fi
  done
}

list_skill_entries() {
  for target in $targets; do
    directory=$(target_skills_dir "$target")
    [ -d "$directory" ] || continue
    for entry in "$directory"/*; do
      [ -e "$entry" ] || [ -L "$entry" ] || continue
      is_preserved_skill "$(basename "$entry")" || printf '%s\n' "$entry"
    done
  done | awk '!seen[$0]++'
}

list_backups() {
  list_skill_entries | while IFS= read -r entry; do
    if [ ! -L "$entry" ]; then printf '%s\n' "$entry"; fi
  done
}

list_removals() {
  if has_target full; then
    removal_paths | while IFS= read -r path; do
      if [ -e "$path" ] || [ -L "$path" ]; then printf '%s\n' "$path"; fi
    done
  fi
  list_skill_entries | while IFS= read -r entry; do
    if [ -L "$entry" ]; then printf '%s\n' "$entry"; fi
  done
  if has_target full; then
    list_agent_removals "$pi_dir/agents"
    for path in "$HOME/.claude/CLAUDE.md" "$HOME/.codex/AGENTS.md" "$HOME/.gemini/GEMINI.md"; do
      if points_to_legacy "$path"; then printf '%s\n' "$path"; fi
    done
    for path in "$pi_dir/AGENTS.md" "$pi_dir/extensions/zion-subagents"; do
      if points_to_ai_docs "$path" || points_to_zion_share "$path"; then printf '%s\n' "$path"; fi
    done
  fi
  if has_target claude-full; then list_agent_removals "$claude_dir/agents"; fi
}

emit_link() {
  printf '%s\t%s\n' "$1" "$2"
}

list_links() {
  for target in $targets; do
    directory=$(target_skills_dir "$target")
    while IFS= read -r skill; do
      [ -n "$skill" ] || continue
      emit_link "$directory/$skill" "$repository_dir/skills/$skill"
    done < "$skills_manifest"
    emit_link "$directory/impeccable" "$(resolve_impeccable "$target")"
    case "$target" in
      full)
        emit_link "$pi_dir/AGENTS.md" "$repository_dir/AGENTS.md"
        emit_link "$pi_dir/extensions/zion-subagents" "$subagents_dir"
        for agent in "$repository_dir"/agents/pi/*.md; do
          emit_link "$pi_dir/agents/$(basename "$agent")" "$agent"
        done ;;
      claude-full)
        emit_link "$claude_dir/CLAUDE.md" "$repository_dir/AGENTS.md"
        for agent in "$repository_dir"/agents/claude/*.md; do
          emit_link "$claude_dir/agents/$(basename "$agent")" "$agent"
        done ;;
    esac
  done | awk '!seen[$0]++'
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
  printf '%s\n' 'Setup zion-ai' "Checkout: $repository_dir" "Alvos: $targets"
  if has_target full; then printf 'Pi: %s\n' "$pi_dir"; fi
  if has_target claude || has_target claude-full; then printf 'Claude Code: %s\n' "$claude_dir"; fi
  printf '\n%s\n' 'Será removido (links e legado ai-docs/Forge, sem backup):'
  removals=$(list_removals)
  if [ -n "$removals" ]; then printf '%s\n' "$removals" | sed 's/^/  - /'; else printf '%s\n' '  (nada)'; fi
  printf '\n%s\n' 'Será movido para backup (<nome>.backup-<data>):'
  backups=$(list_backups)
  if [ -n "$backups" ]; then printf '%s\n' "$backups" | sed 's/^/  - /'; else printf '%s\n' '  (nada)'; fi
  printf '\n%s\n' 'Preservado: programas e configurações dos agentes (inclusive OpenCode), skills ai-memory-*, herdr-board, itens com ponto e *.backup-*.' 'Arquivos reais no lugar de um link novo são movidos para <arquivo>.backup-<data>.'
  printf '\n%s\n' 'Será clonado:'
  printf '  %s@%s -> %s\n' "$impeccable_repository" "$impeccable_commit" "$impeccable_dir"
  if has_target full; then printf '  %s@%s -> %s\n' "$subagents_repository" "$subagents_commit" "$subagents_dir"; fi
  printf '\n%s\n' 'Será linkado:'
  list_links | while IFS="$tab" read -r link target; do printf '  %s -> %s\n' "$link" "$target"; done
  if has_target full; then
    printf '\n%s\n' 'Pacote Pi:'
    if command -v pi >/dev/null 2>&1; then
      printf '  pi install %s\n' "$pi_acp_package"
    else
      printf '  pi não encontrado no PATH; instale-o e rode o setup de novo para instalar %s.\n' "$pi_acp_package"
    fi
  fi
  if has_target full || has_target claude-full; then
    printf '\n%s\n' 'rtk:'
    if command -v rtk >/dev/null 2>&1; then
      if has_target full; then printf '%s\n' '  rtk init -g --agent pi --auto-patch'; fi
      if has_target claude-full; then printf '%s\n' '  rtk init -g --auto-patch'; fi
    else
      printf '%s\n' '  rtk não encontrado no PATH; instale-o e rode o setup de novo para configurá-lo.'
    fi
  fi
}

validate_entry() {
  case "${HOME:-}" in
    ""|/) printf 'HOME inválido, caminho recusado: %s\n' "$1" >&2; return 1 ;;
    /*) ;;
    *) printf 'HOME inválido, caminho recusado: %s\n' "$1" >&2; return 1 ;;
  esac
  case "/$1/" in
    */../*) printf 'Caminho com .. recusado: %s\n' "$1" >&2; return 1 ;;
  esac
  case "$1" in
    "$HOME"/?*) ;;
    *) printf 'Caminho fora da pasta pessoal recusado: %s\n' "$1" >&2; return 1 ;;
  esac
  real_home=$(cd "$HOME" 2>/dev/null && pwd -P) || real_home=
  real_parent=$(cd "$(dirname "$1")" 2>/dev/null && pwd -P) || real_parent=
  case "$real_home" in
    ""|/) printf 'HOME inválido, caminho recusado: %s\n' "$1" >&2; return 1 ;;
  esac
  case "$real_parent" in
    "$real_home"|"$real_home"/*) ;;
    *) printf 'Caminho fora da pasta pessoal recusado: %s\n' "$1" >&2; return 1 ;;
  esac
}

validate_home() {
  case "${HOME:-}" in
    ""|/) ;;
    /*)
      case "$HOME/" in
        */../*) ;;
        *) return 0 ;;
      esac ;;
  esac
  printf 'HOME inválido (precisa ser absoluto, diferente de / e sem ..): %s\n' "${HOME:-}" >&2
  return 1
}

validate_destination() {
  probe=$(dirname "$1")
  while [ ! -d "$probe" ]; do
    next=$(dirname "$probe")
    [ "$next" != "$probe" ] || break
    probe=$next
  done
  real_home=$(cd "$HOME" 2>/dev/null && pwd -P) || real_home=
  real_probe=$(cd "$probe" 2>/dev/null && pwd -P) || real_probe=
  case "$real_home" in
    ""|/) printf 'HOME inválido, destino recusado: %s\n' "$1" >&2; return 1 ;;
  esac
  case "$real_probe" in
    "$real_home"|"$real_home"/*) return 0 ;;
  esac
  printf 'Destino fora da pasta pessoal recusado: %s\n' "$1" >&2
  return 1
}

validate_destinations() {
  validate_destination "$impeccable_dir" || return 1
  if has_target full; then validate_destination "$subagents_dir" || return 1; fi
  links=$(list_links)
  printf '%s\n' "$links" | while IFS="$tab" read -r link target; do
    [ -z "$link" ] || validate_destination "$link" || exit 1
  done
}

validate_entries() {
  printf '%s\n' "$1" | while IFS= read -r path; do
    [ -z "$path" ] || validate_entry "$path" || exit 1
  done
}

remove_entry() {
  validate_entry "$1" || return 1
  if [ -L "$1" ] || [ -f "$1" ]; then rm -f "$1"; else rm -rf "$1"; fi
  printf '  apagado: %s\n' "$1"
}

backup_entry() {
  validate_entry "$1" || return 1
  backup_path="$1.backup-$(date +%Y%m%d%H%M%S)"
  while [ -e "$backup_path" ] || [ -L "$backup_path" ]; do backup_path="$backup_path-$$"; done
  mv "$1" "$backup_path"
  printf '  movido para backup: %s -> %s\n' "$1" "$backup_path"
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
  else
    git -C "$destination" remote set-url origin "$repository"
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

report_impeccable_fallbacks() {
  for target in $targets; do
    used=$(resolve_impeccable "$target")
    expected="$impeccable_dir/$(target_impeccable_subdir "$target")"
    if [ "$used" != "$expected" ]; then
      printf '  impeccable de %s: usando %s (ausente: %s)\n' "$target" "$used" "$expected"
    fi
  done
}

install_pi_package() {
  if ! command -v pi >/dev/null 2>&1; then
    printf 'Aviso: pi não encontrado no PATH; %s não foi instalado.\n' "$pi_acp_package" >&2
    return 0
  fi
  printf '\n%s\n' 'Instalando pacote Pi:'
  pi install "$pi_acp_package" || printf 'Aviso: falha ao instalar %s.\n' "$pi_acp_package" >&2
}

configure_rtk() {
  has_target full || has_target claude-full || return 0
  if ! command -v rtk >/dev/null 2>&1; then return 0; fi
  printf '\n%s\n' 'Configurando rtk:'
  if has_target full; then
    rtk init -g --agent pi --auto-patch || printf '%s\n' 'Aviso: falha ao configurar rtk para o Pi.' >&2
  fi
  if has_target claude-full; then
    rtk init -g --auto-patch || printf '%s\n' 'Aviso: falha ao configurar rtk para o Claude Code.' >&2
  fi
}

verify_impeccable() {
  for target in $targets; do
    used=$(resolve_impeccable "$target")
    [ -f "$used/SKILL.md" ] || {
      printf 'impeccable sem SKILL.md para %s em %s; nada foi alterado.\n' "$target" "$used" >&2
      return 1
    }
  done
}

install() {
  validate_home || return 1
  check_skills
  validate_destinations || return 1
  print_plan
  removals=$(list_removals)
  backups=$(list_backups)
  validate_entries "$removals" || return 1
  validate_entries "$backups" || return 1
  confirm 'Aplicar a instalação (remover os itens e mover os reais para backup)?' || return 1
  printf '\n%s\n' 'Baixando:'
  fetch_pinned "$impeccable_repository" "$impeccable_commit" "$impeccable_dir"
  if has_target full; then fetch_pinned "$subagents_repository" "$subagents_commit" "$subagents_dir"; fi
  verify_impeccable || return 1
  report_impeccable_fallbacks
  printf '\n%s\n' 'Limpando:'
  printf '%s\n' "$removals" | while IFS= read -r path; do
    [ -z "$path" ] || remove_entry "$path"
  done
  printf '%s\n' "$backups" | while IFS= read -r path; do
    [ -z "$path" ] || backup_entry "$path"
  done
  printf '\n%s\n' 'Linkando:'
  list_links | while IFS="$tab" read -r link target; do link_entry "$link" "$target"; done
  if has_target full; then install_pi_package; fi
  configure_rtk
  printf '\n%s\n' 'Instalação concluída. Reinicie os agentes configurados para recarregar.'
}

main() {
  for option in "$@"; do
    case "$option" in
      --list|--install|--backup)
        [ -z "$mode" ] || { print_usage >&2; return 2; }
        mode=$option ;;
      --force)
        [ -z "$mode" ] || { print_usage >&2; return 2; }
        mode=--install
        assume_yes=yes ;;
      --claude) add_target full; add_target claude-full ;;
      --yes) assume_yes=yes ;;
      --help|-h) print_usage; return 0 ;;
      -*) print_usage >&2; return 2 ;;
      *)
        is_known_target "$option" || { print_usage >&2; return 2; }
        add_target "$option" ;;
    esac
  done
  case "$mode" in
    --list|--install)
      [ -n "$targets" ] || select_targets || return 1
      if [ "$mode" = --list ]; then validate_home || return 1; check_skills; print_plan; else install; fi ;;
    --backup)
      [ -z "$targets" ] || { print_usage >&2; return 2; }
      if [ "$assume_yes" = yes ]; then exec sh "$repository_dir/scripts/aidoc.sh" --backup --yes; else exec sh "$repository_dir/scripts/aidoc.sh" --backup; fi ;;
    *) print_usage >&2; return 2 ;;
  esac
}

if [ -z "${ZION_SETUP_SOURCE_ONLY:-}" ]; then main "$@"; fi
