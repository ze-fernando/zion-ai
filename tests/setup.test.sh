#!/bin/sh

set -eu

repo=$(cd "$(dirname "$0")/.." && pwd -P)
root=$(mktemp -d)
trap 'rm -rf "$root"' EXIT
trap 'exit 130' INT TERM
GIT_CONFIG_GLOBAL=/dev/null
GIT_CONFIG_NOSYSTEM=1
ZION_SETUP_TEST=1
export GIT_CONFIG_GLOBAL GIT_CONFIG_NOSYSTEM ZION_SETUP_TEST

real_path=$PATH
failures=0
checks=0
case_number=0
status=0
output=

pass() {
  checks=$((checks + 1))
}

fail() {
  checks=$((checks + 1))
  failures=$((failures + 1))
  printf 'FALHA [%s]: %s\n' "$current" "$1"
}

assert_status() {
  if [ "$status" -eq "$1" ]; then pass; else fail "status esperado $1, obtido $status"; fi
}

assert_contains() {
  if printf '%s\n' "$output" | grep -Fq -- "$1"; then pass; else fail "saída sem: $1"; fi
}

assert_not_contains() {
  if printf '%s\n' "$output" | grep -Fq -- "$1"; then fail "saída com: $1"; else pass; fi
}

assert_link() {
  if [ -L "$1" ] && [ "$(readlink "$1")" = "$2" ]; then pass; else fail "link $1 não aponta para $2"; fi
}

assert_exists() {
  if [ -e "$1" ] || [ -L "$1" ]; then pass; else fail "ausente: $1"; fi
}

assert_absent() {
  if [ -e "$1" ] || [ -L "$1" ]; then fail "presente: $1"; else pass; fi
}

assert_file_contains() {
  if [ -f "$1" ] && grep -Fq -- "$2" "$1"; then pass; else fail "$1 sem: $2"; fi
}

assert_file_lacks() {
  if [ ! -f "$1" ]; then fail "arquivo ausente: $1"; elif grep -Fq -- "$2" "$1"; then fail "$1 com: $2"; else pass; fi
}

assert_failure() {
  if [ "$status" -ne 0 ]; then pass; else fail 'status esperado diferente de 0'; fi
}

assert_untouched() {
  assert_exists "$1/foreign-skill"
  assert_no_skills_in "$1"
}

other_skill_dirs() {
  for candidate in .claude/skills .agents/skills .gemini/antigravity/skills .config/opencode/skills .copilot/skills .pi/agent/skills; do
    [ "$candidate" = "$1" ] || printf '%s\n' "$candidate"
  done
}

make_fake_repo() {
  directory=$1
  shift
  mkdir -p "$directory"
  for sub in "$@"; do
    mkdir -p "$directory/$sub"
    printf '%s\n' "$sub" > "$directory/$sub/SKILL.md"
  done
  if [ "$#" -eq 0 ]; then printf 'x\n' > "$directory/file"; fi
  git -C "$directory" init --quiet
  git -C "$directory" add -A
  git -C "$directory" -c user.name=t -c user.email=t@t commit --quiet -m init
}

make_path_dirs() {
  basic="$root/basic"
  mkdir -p "$basic"
  for tool in sh git ls ln mv rm mkdir date readlink basename dirname sed awk cat grep sort uname env head tr id cp chmod mktemp find expr; do
    found=$(command -v "$tool" 2>/dev/null || true)
    case "$found" in
      /*) ln -sf "$found" "$basic/$tool" ;;
    esac
  done
  fakes="$root/fakes"
  mkdir -p "$fakes"
  for tool in pi rtk; do
    printf '#!/bin/sh\nprintf "%s %%s\\n" "$*" >> "$CALLS"\n' "$tool" > "$fakes/$tool"
    chmod +x "$fakes/$tool"
  done
}

new_case() {
  current=$1
  case_number=$((case_number + 1))
  home="$root/case-$case_number/home"
  mkdir -p "$home"
  HOME=$home
  PI_CODING_AGENT_DIR="$home/.pi/agent"
  CALLS="$root/case-$case_number/calls"
  : > "$CALLS"
  PATH="$fakes:$basic"
  export HOME PI_CODING_AGENT_DIR CALLS PATH
  ZION_IMPECCABLE_REPOSITORY="file://$root/impeccable"
  ZION_IMPECCABLE_COMMIT=$imp_commit
  ZION_SUBAGENTS_REPOSITORY="file://$root/subagents"
  ZION_SUBAGENTS_COMMIT=$sub_commit
  export ZION_IMPECCABLE_REPOSITORY ZION_IMPECCABLE_COMMIT ZION_SUBAGENTS_REPOSITORY ZION_SUBAGENTS_COMMIT
  share="$home/.local/share/zion"
}

without_tools() {
  PATH="$basic"
  export PATH
}

run() {
  status=0
  output=$(sh "$repo/setup.sh" "$@" 2>&1 < "$stdin_file") || status=$?
}

feed() {
  stdin_file="$root/stdin"
  printf '%s' "$1" > "$stdin_file"
}

skill_names() {
  grep -v '^$' "$repo/skills.txt"
}

assert_skills_in() {
  while IFS= read -r skill; do
    assert_link "$1/$skill" "$repo/skills/$skill"
  done < "$repo/skills.txt"
}

assert_no_skills_in() {
  first=$(skill_names | head -n 1)
  assert_absent "$1/$first"
}

seed_foreign() {
  mkdir -p "$1"
  mkdir -p "$1/foreign-skill" "$1/ai-memory-save" "$1/.system"
  printf 'x\n' > "$1/herdr-board"
}

assert_preserved() {
  assert_exists "$1/ai-memory-save"
  assert_exists "$1/herdr-board"
  assert_exists "$1/.system"
  assert_absent "$1/foreign-skill"
}

make_fake_repo "$root/impeccable" .pi/skills/impeccable .claude/skills/impeccable .agents/skills/impeccable .agent/skills/impeccable .opencode/skills/impeccable .github/skills/impeccable
imp_commit=$(git -C "$root/impeccable" rev-parse HEAD)
make_fake_repo "$root/impeccable-partial" .claude/skills/impeccable .agents/skills/impeccable
imp_partial_commit=$(git -C "$root/impeccable-partial" rev-parse HEAD)
make_fake_repo "$root/impeccable-claude-only" .claude/skills/impeccable
imp_claude_commit=$(git -C "$root/impeccable-claude-only" rev-parse HEAD)
make_fake_repo "$root/impeccable-none" .pi/skills/impeccable
imp_none_commit=$(git -C "$root/impeccable-none" rev-parse HEAD)
make_fake_repo "$root/subagents"
sub_commit=$(git -C "$root/subagents" rev-parse HEAD)
make_path_dirs
feed ''

new_case 'help'
run --help
assert_status 0
assert_contains 'Uso: sh setup.sh --list'
assert_contains 'claude-full'

new_case 'opcao desconhecida'
run --bogus
assert_status 2
assert_contains 'Uso:'

new_case 'alvo desconhecido'
run --list bogus
assert_status 2
assert_contains 'Uso:'

new_case 'modo duplicado'
run --list --install full
assert_status 2

new_case 'sem modo'
run full
assert_status 2

new_case 'list full'
run --list full
assert_status 0
assert_contains 'Alvos: full'
assert_contains "$HOME/.pi/agent/skills/impeccable -> $share/impeccable/.pi/skills/impeccable"
assert_contains "$HOME/.pi/agent/AGENTS.md -> $repo/AGENTS.md"
assert_contains "$HOME/.pi/agent/extensions/zion-subagents -> $share/zion-subagents"
assert_contains 'zion-subagents'
assert_contains 'pi install npm:pi-agy-acp@0.2.9'
assert_contains 'rtk init -g --agent pi --auto-patch'
assert_not_contains 'rtk init -g --auto-patch'
assert_absent "$home/.pi"
assert_absent "$share"

new_case 'list sem pi e rtk'
without_tools
run --list full claude-full
assert_status 0
assert_contains 'pi não encontrado no PATH'
assert_contains 'rtk não encontrado no PATH'

new_case 'list claude'
run --list claude
assert_status 0
assert_contains "$HOME/.claude/skills/impeccable -> $share/impeccable/.claude/skills/impeccable"
assert_not_contains 'CLAUDE.md'
assert_not_contains 'pi install'
assert_not_contains 'rtk:'
assert_not_contains 'zion-subagents'

new_case 'list codex agy opencode copilot'
run --list codex agy opencode copilot codex
assert_status 0
assert_contains "$HOME/.agents/skills/impeccable -> $share/impeccable/.agents/skills/impeccable"
assert_contains "$HOME/.gemini/antigravity/skills/impeccable -> $share/impeccable/.agent/skills/impeccable"
assert_contains "$HOME/.config/opencode/skills/impeccable -> $share/impeccable/.opencode/skills/impeccable"
assert_contains "$HOME/.copilot/skills/impeccable -> $share/impeccable/.github/skills/impeccable"
count=$(printf '%s\n' "$output" | grep -c "^  $HOME/.agents/skills/impeccable ->" || true)
if [ "$count" -eq 1 ]; then pass; else fail "duplicado listado $count vezes"; fi

new_case 'list combinacao claude e claude-full'
run --list claude claude-full
assert_status 0
assert_contains "$HOME/.claude/CLAUDE.md -> $repo/AGENTS.md"
assert_contains 'rtk init -g --auto-patch'
assert_not_contains 'rtk init -g --agent pi'
count=$(printf '%s\n' "$output" | grep -c "^  $HOME/.claude/skills/impeccable ->" || true)
if [ "$count" -eq 1 ]; then pass; else fail "link compartilhado listado $count vezes"; fi

new_case 'list lista remocoes'
seed_foreign "$home/.pi/agent/skills"
mkdir -p "$home/.local/share/ai-docs" "$home/.local/share/ai-forge" "$home/.local/bin" "$home/.local/state/ai-docs"
: > "$home/.local/bin/forge"
ln -s "$home/.local/share/ai-docs" "$home/.ai-docs"
mkdir -p "$home/.pi/agent/agents" "$home/.codex" "$home/.gemini" "$home/.claude"
: > "$home/.pi/agent/agents/zion-coder.md"
ln -s "$home/.local/share/ai-docs/x" "$home/.pi/agent/agents/old.md"
: > "$home/.pi/agent/agents/mine.md"
ln -s "$home/.local/share/ai-docs/AGENTS.md" "$home/.codex/AGENTS.md"
ln -s "$home/.local/share/ai-docs/GEMINI.md" "$home/.gemini/GEMINI.md"
ln -s "$repo/AGENTS.md" "$home/.claude/CLAUDE.md"
mkdir -p "$home/.pi/agent/extensions"
ln -s "$home/.local/share/zion/zion-subagents" "$home/.pi/agent/extensions/zion-subagents"
ln -s "$repo/AGENTS.md" "$home/.pi/agent/AGENTS.md"
: > "$home/.pi/agent/real-file"
run --list full
assert_status 0
assert_contains "  - $home/.local/share/ai-docs"
assert_contains "  - $home/.ai-docs"
assert_contains "  - $home/.pi/agent/skills/foreign-skill"
assert_contains "  - $home/.pi/agent/agents/zion-coder.md"
assert_contains "  - $home/.pi/agent/agents/old.md"
assert_not_contains "mine.md"
assert_contains "  - $home/.codex/AGENTS.md"
assert_contains "  - $home/.gemini/GEMINI.md"
assert_not_contains "  - $home/.claude/CLAUDE.md"
assert_contains "  - $home/.pi/agent/extensions/zion-subagents"
assert_contains "  - $home/.pi/agent/AGENTS.md"
assert_not_contains "ai-memory-save"
assert_not_contains "  - $home/.pi/agent/skills/herdr-board"
assert_not_contains ".system"
assert_exists "$home/.pi/agent/skills/foreign-skill"

new_case 'list nada a apagar'
run --list claude
assert_contains '(nada)'

new_case 'list so apaga alvos escolhidos'
seed_foreign "$home/.agents/skills"
seed_foreign "$home/.claude/skills"
run --list codex
assert_contains "  - $home/.agents/skills/foreign-skill"
assert_not_contains "$home/.claude/skills/foreign-skill"

new_case 'list claude-full agentes'
mkdir -p "$home/.claude/agents"
: > "$home/.claude/agents/zion-coder.md"
: > "$home/.claude/agents/other.md"
run --list claude-full
assert_contains "  - $home/.claude/agents/zion-coder.md"
assert_not_contains "other.md"
run --list claude
assert_not_contains "zion-coder.md"

new_case 'list claude apelido'
run --list --claude
assert_status 0
assert_contains 'Alvos: full claude-full'

new_case 'list skill sem SKILL.md'
fake_repo="$root/bad-repo"
rm -rf "$fake_repo"
mkdir -p "$fake_repo/skills" "$fake_repo/scripts"
cp "$repo/setup.sh" "$fake_repo/setup.sh"
printf 'ghost\n\n' > "$fake_repo/skills.txt"
status=0
output=$(sh "$fake_repo/setup.sh" --list claude 2>&1 < "$stdin_file") || status=$?
assert_status 1
assert_contains 'Skill listada sem SKILL.md: ghost'

new_case 'menu valido'
feed '1 2
'
run --list
assert_status 0
assert_contains '7) claude-full'
assert_contains 'Alvos: full claude'

new_case 'menu valido todos'
feed '1 2 3 4 5 6 7 7
'
run --list
assert_status 0
assert_contains 'Alvos: full claude codex agy opencode copilot claude-full'

new_case 'menu vazio'
feed '
'
run --install --yes
assert_status 1
assert_contains 'Nenhum alvo selecionado.'
assert_absent "$home/.pi"
assert_absent "$share"

new_case 'menu sem entrada'
feed ''
run --list
assert_status 1
assert_contains 'Nenhum alvo selecionado.'

new_case 'menu invalido'
feed '1 9
'
run --install --yes
assert_status 1
assert_contains 'Opção inválida: 9'
assert_absent "$home/.pi"
assert_absent "$share"

new_case 'menu glob'
feed '*
'
run --list
assert_status 1
assert_contains 'Opção inválida'

new_case 'menu install'
feed '3
s
'
run --install
assert_status 0
assert_link "$home/.agents/skills/impeccable" "$share/impeccable/.agents/skills/impeccable"
assert_skills_in "$home/.agents/skills"

new_case 'confirmacao negada'
seed_foreign "$home/.agents/skills"
feed 'n
'
run --install codex
assert_status 1
assert_contains 'Setup cancelado. Nada foi alterado.'
assert_exists "$home/.agents/skills/foreign-skill"
assert_no_skills_in "$home/.agents/skills"
assert_absent "$share"

new_case 'confirmacao vazia'
feed ''
run --install full
assert_status 1
assert_absent "$home/.pi/agent/skills"

new_case 'confirmacao afirmativa'
feed 'sim
'
run --install claude
assert_status 0
assert_skills_in "$home/.claude/skills"

for pair in 'codex|.agents/skills|.agents/skills/impeccable' 'agy|.gemini/antigravity/skills|.agent/skills/impeccable' 'opencode|.config/opencode/skills|.opencode/skills/impeccable' 'copilot|.copilot/skills|.github/skills/impeccable' 'claude|.claude/skills|.claude/skills/impeccable'; do
  target=${pair%%|*}
  rest=${pair#*|}
  dest=${rest%%|*}
  src=${rest#*|}
  new_case "install $target"
  seed_foreign "$home/$dest"
  feed ''
  for other in $(other_skill_dirs "$dest"); do seed_foreign "$home/$other"; done
  run --install "$target" --yes
  assert_status 0
  for other in $(other_skill_dirs "$dest"); do assert_untouched "$home/$other"; done
  assert_skills_in "$home/$dest"
  assert_link "$home/$dest/impeccable" "$share/impeccable/$src"
  assert_preserved "$home/$dest"
  assert_exists "$share/impeccable/$src/SKILL.md"
  assert_absent "$share/zion-subagents"
  assert_absent "$home/.pi/agent/AGENTS.md"
  assert_absent "$home/.claude/agents"
  assert_absent "$home/.claude/CLAUDE.md"
  assert_file_lacks "$CALLS" 'pi '
  assert_file_lacks "$CALLS" 'rtk '
  assert_contains 'Instalação concluída'
done

new_case 'install full com pi e rtk'
seed_foreign "$home/.pi/agent/skills"
mkdir -p "$home/.pi/agent/agents" "$home/.local/share/ai-docs" "$home/.local/share/ai-forge" "$home/.local/state/ai-docs" "$home/.local/bin"
: > "$home/.pi/agent/agents/zion-old.md"
: > "$home/.local/bin/forge"
ln -s "$home/.local/share/ai-docs" "$home/.ai-docs"
mkdir -p "$home/.codex" "$home/.gemini"
ln -s "$home/.local/share/ai-docs/a" "$home/.codex/AGENTS.md"
ln -s "$home/.local/share/ai-docs/g" "$home/.gemini/GEMINI.md"
run --install full --yes
assert_status 0
assert_skills_in "$home/.pi/agent/skills"
assert_link "$home/.pi/agent/skills/impeccable" "$share/impeccable/.pi/skills/impeccable"
assert_link "$home/.pi/agent/AGENTS.md" "$repo/AGENTS.md"
assert_link "$home/.pi/agent/extensions/zion-subagents" "$share/zion-subagents"
for agent in "$repo"/agents/pi/*.md; do
  assert_link "$home/.pi/agent/agents/$(basename "$agent")" "$agent"
done
assert_absent "$home/.pi/agent/agents/zion-old.md"
assert_preserved "$home/.pi/agent/skills"
assert_absent "$home/.local/share/ai-docs"
assert_absent "$home/.local/share/ai-forge"
assert_absent "$home/.local/state/ai-docs"
assert_absent "$home/.local/bin/forge"
assert_absent "$home/.ai-docs"
assert_absent "$home/.codex/AGENTS.md"
assert_absent "$home/.gemini/GEMINI.md"
assert_exists "$share/zion-subagents/file"
assert_file_contains "$CALLS" 'pi install npm:pi-agy-acp@0.2.9'
assert_file_contains "$CALLS" 'rtk init -g --agent pi --auto-patch'
assert_file_lacks "$CALLS" 'rtk init -g --auto-patch'
assert_absent "$home/.claude"

new_case 'install full sem pi e sem rtk'
without_tools
run --install full --yes
assert_status 0
assert_contains 'Aviso: pi não encontrado no PATH'
assert_contains 'Instalação concluída'
assert_link "$home/.pi/agent/AGENTS.md" "$repo/AGENTS.md"
assert_file_lacks "$CALLS" 'pi '
assert_file_lacks "$CALLS" 'rtk '

new_case 'install full pi falha'
mkdir -p "$root/failing"
printf '#!/bin/sh\nexit 1\n' > "$root/failing/pi"
chmod +x "$root/failing/pi"
PATH="$root/failing:$basic"
export PATH
run --install full --yes
assert_status 0
assert_contains 'Aviso: falha ao instalar npm:pi-agy-acp@0.2.9'

new_case 'install claude-full'
seed_foreign "$home/.claude/skills"
mkdir -p "$home/.claude/agents"
: > "$home/.claude/agents/zion-old.md"
: > "$home/.claude/agents/mine.md"
run --install claude-full --yes
assert_status 0
assert_skills_in "$home/.claude/skills"
assert_link "$home/.claude/skills/impeccable" "$share/impeccable/.claude/skills/impeccable"
assert_link "$home/.claude/CLAUDE.md" "$repo/AGENTS.md"
for agent in "$repo"/agents/claude/*.md; do
  assert_link "$home/.claude/agents/$(basename "$agent")" "$agent"
done
assert_absent "$home/.claude/agents/zion-old.md"
assert_exists "$home/.claude/agents/mine.md"
assert_preserved "$home/.claude/skills"
assert_file_contains "$CALLS" 'rtk init -g --auto-patch'
assert_file_lacks "$CALLS" '--agent pi'
assert_file_lacks "$CALLS" 'pi install'
assert_absent "$home/.pi"
assert_absent "$share/zion-subagents"

new_case 'install claude e claude-full juntos'
run --install claude claude-full --yes
assert_status 0
assert_skills_in "$home/.claude/skills"
assert_link "$home/.claude/CLAUDE.md" "$repo/AGENTS.md"

new_case 'install --claude apelido'
run --install --claude --yes
assert_status 0
assert_link "$home/.pi/agent/AGENTS.md" "$repo/AGENTS.md"
assert_link "$home/.claude/CLAUDE.md" "$repo/AGENTS.md"
assert_file_contains "$CALLS" 'pi install npm:pi-agy-acp@0.2.9'
assert_file_contains "$CALLS" 'rtk init -g --agent pi --auto-patch'
assert_file_contains "$CALLS" 'rtk init -g --auto-patch'

new_case 'install --force'
run --force codex
assert_status 0
assert_skills_in "$home/.agents/skills"

new_case 'install multiplos alvos'
run --install codex agy codex --yes
assert_status 0
assert_skills_in "$home/.agents/skills"
assert_skills_in "$home/.gemini/antigravity/skills"
assert_absent "$home/.copilot"

new_case 'opencode nao apagado'
mkdir -p "$home/.opencode" "$home/.config/opencode" "$home/.local/share/opencode" "$home/.local/state/opencode" "$home/.cache/opencode"
printf 'keep\n' > "$home/.config/opencode/opencode.json"
run --install full opencode --yes
assert_status 0
assert_exists "$home/.opencode"
assert_exists "$home/.local/share/opencode"
assert_exists "$home/.local/state/opencode"
assert_exists "$home/.cache/opencode"
assert_file_contains "$home/.config/opencode/opencode.json" keep
assert_skills_in "$home/.config/opencode/skills"

new_case 'backup de arquivo real'
mkdir -p "$home/.pi/agent"
printf 'meu\n' > "$home/.pi/agent/AGENTS.md"
run --install full --yes
assert_status 0
assert_contains 'preservado:'
assert_link "$home/.pi/agent/AGENTS.md" "$repo/AGENTS.md"
backup=$(ls "$home/.pi/agent" | grep '^AGENTS.md.backup-' | head -n 1 || true)
if [ -n "$backup" ]; then pass; else fail 'backup não criado'; fi
assert_file_contains "$home/.pi/agent/$backup" meu

new_case 'reinstalacao reaproveita clone'
run --install codex --yes
assert_status 0
run --install codex --yes
assert_status 0
assert_skills_in "$home/.agents/skills"

new_case 'impeccable fallback agents'
ZION_IMPECCABLE_REPOSITORY="file://$root/impeccable-partial"
ZION_IMPECCABLE_COMMIT=$imp_partial_commit
export ZION_IMPECCABLE_REPOSITORY ZION_IMPECCABLE_COMMIT
run --install agy copilot claude --yes
assert_status 0
assert_link "$home/.gemini/antigravity/skills/impeccable" "$share/impeccable/.agents/skills/impeccable"
assert_link "$home/.copilot/skills/impeccable" "$share/impeccable/.agents/skills/impeccable"
assert_link "$home/.claude/skills/impeccable" "$share/impeccable/.claude/skills/impeccable"
assert_contains 'impeccable de agy: usando'
assert_contains 'impeccable de copilot: usando'
assert_not_contains 'impeccable de claude:'

new_case 'impeccable fallback claude'
ZION_IMPECCABLE_REPOSITORY="file://$root/impeccable-claude-only"
ZION_IMPECCABLE_COMMIT=$imp_claude_commit
export ZION_IMPECCABLE_REPOSITORY ZION_IMPECCABLE_COMMIT
run --install codex --yes
assert_status 0
assert_link "$home/.agents/skills/impeccable" "$share/impeccable/.claude/skills/impeccable"

new_case 'impeccable sem fallback'
ZION_IMPECCABLE_REPOSITORY="file://$root/impeccable-none"
ZION_IMPECCABLE_COMMIT=$imp_none_commit
export ZION_IMPECCABLE_REPOSITORY ZION_IMPECCABLE_COMMIT
seed_foreign "$home/.copilot/skills"
run --install copilot --yes
assert_status 1
assert_contains 'impeccable sem SKILL.md'
assert_exists "$home/.copilot/skills/foreign-skill"
assert_no_skills_in "$home/.copilot/skills"

new_case 'remove_entry recusa fora do home'
status=0
output=$(cd "$repo" && ZION_SETUP_SOURCE_ONLY=1 sh -c '. ./setup.sh; remove_entry /etc/zion-x' 2>&1) || status=$?
assert_status 1
assert_contains 'Caminho fora da pasta pessoal recusado'
status=0
output=$(cd "$repo" && ZION_SETUP_SOURCE_ONLY=1 sh -c '. ./setup.sh; remove_entry "$HOME"' 2>&1) || status=$?
assert_status 1

new_case 'remove_entry apaga dentro do home'
mkdir -p "$home/dir/sub"
: > "$home/file"
status=0
output=$(cd "$repo" && ZION_SETUP_SOURCE_ONLY=1 sh -c '. ./setup.sh; remove_entry "$HOME/dir"; remove_entry "$HOME/file"' 2>&1) || status=$?
assert_status 0
assert_absent "$home/dir"
assert_absent "$home/file"

new_case 'remove_entry recusa HOME vazio'
: > "$root/case-$case_number/victim"
status=0
output=$(cd "$repo" && HOME='' ZION_SETUP_SOURCE_ONLY=1 sh -c ". ./setup.sh; remove_entry \"$root/case-$case_number/victim\"" 2>&1) || status=$?
assert_status 1
assert_exists "$root/case-$case_number/victim"
status=0
output=$(cd "$repo" && HOME=/ ZION_SETUP_SOURCE_ONLY=1 sh -c ". ./setup.sh; remove_entry \"$root/case-$case_number/victim\"" 2>&1) || status=$?
assert_status 1
assert_exists "$root/case-$case_number/victim"
status=0
output=$(cd "$repo" && HOME=relative ZION_SETUP_SOURCE_ONLY=1 sh -c ". ./setup.sh; remove_entry relative/x" 2>&1) || status=$?
assert_status 1

new_case 'remove_entry recusa componente ..'
: > "$root/case-$case_number/victim"
mkdir -p "$home/a"
status=0
output=$(cd "$repo" && ZION_SETUP_SOURCE_ONLY=1 sh -c '. ./setup.sh; remove_entry "$HOME/a/../../victim"' 2>&1) || status=$?
assert_status 1
assert_contains '..'
assert_exists "$root/case-$case_number/victim"

new_case 'remove_entry recusa pai real fora do home'
mkdir -p "$root/case-$case_number/outside"
: > "$root/case-$case_number/outside/victim"
ln -s "$root/case-$case_number/outside" "$home/link"
status=0
output=$(cd "$repo" && ZION_SETUP_SOURCE_ONLY=1 sh -c '. ./setup.sh; remove_entry "$HOME/link/victim"' 2>&1) || status=$?
assert_status 1
assert_exists "$root/case-$case_number/outside/victim"

new_case 'skills symlink para fora do home'
outside="$root/case-$case_number/outside"
seed_foreign "$outside"
ln -s "$outside/foreign-skill" "$outside/linked"
mkdir -p "$home/.agents"
ln -s "$outside" "$home/.agents/skills"
run --install codex --yes
assert_status 1
assert_contains 'recusado'
assert_exists "$outside/foreign-skill"
assert_exists "$outside/linked"
assert_exists "$outside/ai-memory-save"
assert_no_skills_in "$outside"
assert_absent "$share"

new_case 'prevalidacao aborta sem apagar'
outside="$root/case-$case_number/outside"
seed_foreign "$outside"
mkdir -p "$home/.local/share/ai-docs" "$home/.pi/agent"
ln -s "$outside" "$home/.pi/agent/skills"
run --install full --yes
assert_status 1
assert_contains 'recusado'
assert_exists "$home/.local/share/ai-docs"
assert_exists "$outside/foreign-skill"
assert_absent "$share"

new_case 'skills reais vao para backup'
mkdir -p "$home/.agents/skills/foreign-skill" "$home/.agents/skills/zion-custom" "$home/.agents/skills/old.backup-1" "$home/.agents/skills/ai-memory-x"
printf 'dados\n' > "$home/.agents/skills/foreign-skill/f"
printf 'x\n' > "$home/.agents/skills/loose-file"
ln -s "$home/elsewhere" "$home/.agents/skills/some-link"
run --list codex
assert_contains 'Será removido (links'
assert_contains 'Será movido para backup'
assert_contains "  - $home/.agents/skills/some-link"
run --install codex --yes
assert_status 0
assert_absent "$home/.agents/skills/foreign-skill"
assert_absent "$home/.agents/skills/zion-custom"
assert_absent "$home/.agents/skills/loose-file"
assert_absent "$home/.agents/skills/some-link"
assert_exists "$home/.agents/skills/old.backup-1"
assert_exists "$home/.agents/skills/ai-memory-x"
backup=$(ls "$home/.agents/skills" | grep '^foreign-skill.backup-' | head -n 1 || true)
if [ -n "$backup" ]; then pass; else fail 'backup de skill não criado'; fi
assert_file_contains "$home/.agents/skills/$backup/f" dados
for stem in zion-custom loose-file; do
  backup=$(ls "$home/.agents/skills" | grep "^$stem.backup-" | head -n 1 || true)
  if [ -n "$backup" ]; then pass; else fail "backup de $stem não criado"; fi
done
run --install codex --yes
assert_status 0
count=$(ls "$home/.agents/skills" | grep -c '^foreign-skill.backup-' || true)
if [ "$count" -eq 1 ]; then pass; else fail "backup duplicado: $count"; fi

new_case 'force combinado com outros modos'
seed_foreign "$home/.agents/skills"
run --list codex --force
assert_status 2
assert_contains 'Uso:'
run --force --list codex
assert_status 2
run --backup --force
assert_status 2
run --install codex --force
assert_status 2
assert_exists "$home/.agents/skills/foreign-skill"
assert_no_skills_in "$home/.agents/skills"
assert_absent "$share"

new_case 'fetch falha antes de limpar'
seed_foreign "$home/.pi/agent/skills"
mkdir -p "$home/.local/share/ai-docs"
ZION_IMPECCABLE_REPOSITORY="file://$root/inexistente"
export ZION_IMPECCABLE_REPOSITORY
run --install full --yes
assert_failure
assert_exists "$home/.pi/agent/skills/foreign-skill"
assert_exists "$home/.local/share/ai-docs"
assert_no_skills_in "$home/.pi/agent/skills"

new_case 'fetch do subagents falha antes de limpar'
seed_foreign "$home/.pi/agent/skills"
ZION_SUBAGENTS_REPOSITORY="file://$root/inexistente"
export ZION_SUBAGENTS_REPOSITORY
run --install full --yes
assert_failure
assert_exists "$home/.pi/agent/skills/foreign-skill"
assert_no_skills_in "$home/.pi/agent/skills"

new_case 'variaveis de repositorio exigem flag de teste'
output=$(ZION_SETUP_TEST= sh "$repo/setup.sh" --list full 2>&1 < "$stdin_file") || status=$?
assert_contains 'https://github.com/pbakaus/impeccable.git@160d91b474822861cdc0613f3d5d65738c2d97ac'
assert_contains 'https://github.com/ze-fernando/zion-subagents.git@19cedd24801e0b4bc40590db428f16d227e555fd'
assert_not_contains "file://$root"
run --list full
assert_contains "file://$root/impeccable@$imp_commit"

new_case 'rtk falha vira aviso'
mkdir -p "$root/failing-rtk"
printf '#!/bin/sh\nexit 1\n' > "$root/failing-rtk/rtk"
chmod +x "$root/failing-rtk/rtk"
PATH="$root/failing-rtk:$basic"
export PATH
run --install full claude-full --yes
assert_status 0
assert_contains 'Aviso: falha ao configurar rtk'
assert_contains 'Instalação concluída'

new_case 'backup com alvos'
run --backup codex
assert_status 2
assert_contains 'Uso:'
run --backup --claude
assert_status 2

new_case 'link para o checkout fora de ai-docs'
mkdir -p "$home/.pi/agent/agents"
ln -s "$repo/agents/pi/zion-coder.md" "$home/.pi/agent/agents/mine-link.md"
ln -s "${repo}-other/x" "$home/.pi/agent/agents/other-link.md"
run --list full
assert_contains "  - $home/.pi/agent/agents/mine-link.md"
assert_not_contains "other-link.md"

new_case 'backup delega ao aidoc'
stub="$root/stub-repo"
rm -rf "$stub"
mkdir -p "$stub/scripts"
cp "$repo/setup.sh" "$stub/setup.sh"
printf 'printf "aidoc %%s\\n" "$*"\n' > "$stub/scripts/aidoc.sh"
status=0
output=$(sh "$stub/setup.sh" --backup 2>&1 < "$stdin_file") || status=$?
assert_status 0
assert_contains 'aidoc --backup'
status=0
output=$(sh "$stub/setup.sh" --backup --yes 2>&1 < "$stdin_file") || status=$?
assert_contains 'aidoc --backup --yes'

for mode in --install --list; do
  new_case "HOME vazio em $mode"
  status=0
  output=$(cd "$root/case-$case_number" && HOME='' sh "$repo/setup.sh" $mode codex --yes 2>&1 < "$stdin_file") || status=$?
  assert_status 1
  assert_contains 'HOME inválido'
  assert_not_contains 'Baixando'
  assert_absent "$home/.local"

  new_case "HOME relativo em $mode"
  status=0
  output=$(cd "$root/case-$case_number" && HOME=home sh "$repo/setup.sh" $mode codex --yes 2>&1 < "$stdin_file") || status=$?
  assert_status 1
  assert_contains 'HOME inválido'
  assert_absent "$home/.local"
  assert_absent "$home/.agents"

  new_case "HOME raiz em $mode"
  status=0
  output=$(HOME=/ sh "$repo/setup.sh" $mode codex --yes 2>&1 < "$stdin_file") || status=$?
  assert_status 1
  assert_contains 'HOME inválido'

  new_case "HOME com .. em $mode"
  status=0
  output=$(HOME="$home/../home" sh "$repo/setup.sh" $mode codex --yes 2>&1 < "$stdin_file") || status=$?
  assert_status 1
  assert_contains 'HOME inválido'
  assert_absent "$home/.local"
  assert_absent "$home/.agents"
done

new_case 'pasta de skills symlink para fora e vazia'
outside="$root/case-$case_number/outside"
mkdir -p "$outside" "$home/.agents"
ln -s "$outside" "$home/.agents/skills"
run --install codex --yes
assert_status 1
assert_contains 'recusad'
assert_absent "$outside/impeccable"
assert_no_skills_in "$outside"
assert_absent "$share"
run --list codex
assert_status 0

new_case 'pasta de agents symlink para fora e vazia'
outside="$root/case-$case_number/outside"
mkdir -p "$outside" "$home/.pi/agent"
ln -s "$outside" "$home/.pi/agent/agents"
run --install full --yes
assert_status 1
assert_contains 'recusad'
assert_absent "$outside/zion-coder.md"
assert_absent "$home/.pi/agent/skills"
assert_absent "$share"

new_case 'ancestral inexistente de skills resolve para fora'
outside="$root/case-$case_number/outside"
mkdir -p "$outside"
ln -s "$outside" "$home/.config"
run --install opencode --yes
assert_status 1
assert_contains 'recusad'
assert_absent "$outside/opencode"
assert_absent "$share"

new_case 'zion_share resolve para fora'
outside="$root/case-$case_number/outside"
mkdir -p "$outside"
ln -s "$outside" "$home/.local"
run --install claude --yes
assert_status 1
assert_contains 'recusad'
assert_absent "$outside/share"
assert_absent "$home/.claude"

new_case 'sem entradas a limpar instala'
run --install claude --yes
assert_status 0
assert_contains '(nada)'
assert_skills_in "$home/.claude/skills"

new_case 'link para share de outro nome'
mkdir -p "$home/.pi/agent/extensions"
ln -s "${share}-other/zion-subagents" "$home/.pi/agent/extensions/zion-subagents"
run --list full
assert_not_contains "  - $home/.pi/agent/extensions/zion-subagents"
rm -f "$home/.pi/agent/extensions/zion-subagents"
ln -s "$share/zion-other" "$home/.pi/agent/extensions/zion-subagents"
run --list full
assert_contains "  - $home/.pi/agent/extensions/zion-subagents"
rm -f "$home/.pi/agent/extensions/zion-subagents"
ln -s "$share" "$home/.pi/agent/extensions/zion-subagents"
run --list full
assert_contains "  - $home/.pi/agent/extensions/zion-subagents"

new_case 'cabecalho rtk so com alvo rtk'
run --install codex --yes
assert_status 0
assert_not_contains 'Configurando rtk:'
run --install claude-full --yes
assert_status 0
assert_contains 'Configurando rtk:'

new_case 'clone reaproveitado troca a origem'
run --install codex --yes
assert_status 0
ZION_IMPECCABLE_REPOSITORY="file://$root/impeccable-partial"
ZION_IMPECCABLE_COMMIT=$imp_partial_commit
export ZION_IMPECCABLE_REPOSITORY ZION_IMPECCABLE_COMMIT
run --install codex --yes
assert_status 0
assert_file_contains "$share/impeccable/.git/config" "$root/impeccable-partial"

printf '\n%s verificações, %s falhas\n' "$checks" "$failures"
[ "$failures" -eq 0 ]
