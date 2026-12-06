#!/bin/sh

set -eu

script_path=$0
while [ -L "$script_path" ]; do
  target_path=$(readlink "$script_path")
  case "$target_path" in
    /*) script_path=$target_path ;;
    *) script_path=$(dirname "$script_path")/$target_path ;;
  esac
done
repository_dir=$(cd "$(dirname "$script_path")/.." && pwd -P)
assume_yes=false
usage() {
  printf '%s\n' 'Uso: sh setup.sh [--install|--backup] [--yes]'
}

confirm() {
  [ "$assume_yes" = false ] || return 0
  printf '%s [s/N] ' "$1"
  read -r answer || answer=
  case "$answer" in
    s|S|sim|Sim|SIM|y|Y|yes) return 0 ;;
  esac
  printf '\nOperação cancelada. Nada foi alterado.\n' >&2
  return 1
}

backup() {
  cd "$repository_dir"
  if [ "$(git rev-parse --show-toplevel)" != "$repository_dir" ]; then
    printf '%s\n' 'O backup exige um checkout Git do ai-docs.' >&2
    return 1
  fi
  branch=$(git symbolic-ref --quiet --short HEAD) || {
    printf '%s\n' 'Selecione uma branch antes de executar o backup.' >&2
    return 1
  }
  origin_destinations=$(git remote get-url --push --all origin 2>/dev/null | wc -l)
  if [ "$origin_destinations" -ne 1 ]; then
    printf '%s\n' 'Configure um único destino de push para o remoto origin.' >&2
    return 1
  fi
  set -- ':(glob,icase)**/.env*' ':(glob,icase)**/.env*/**' \
    ':(glob,icase)**/*.env' ':(glob,icase)**/*.env.*' \
    ':(glob,icase)**/env' ':(glob,icase)**/env.*'
  restricted_paths=$(git ls-files -- "$@")
  if [ -n "$restricted_paths" ]; then
    printf '%s\n' 'O índice contém caminhos de variáveis de ambiente. Backup bloqueado.' >&2
    return 1
  fi
  if git rev-parse --verify --quiet HEAD >/dev/null; then
    restricted_commit=$(git log -1 --full-history --format=%H HEAD -- "$@")
    if [ -n "$restricted_commit" ]; then
      printf '%s\n' 'O histórico da branch contém caminhos de variáveis de ambiente. Backup bloqueado.' >&2
      return 1
    fi
  fi
  printf 'Checkout: %s\nDestino: origin (branch %s)\n' "$repository_dir" "$branch"
  confirm 'Registrar alterações do índice e dos arquivos rastreados e publicar a branch, incluindo commits locais pendentes?' || return 1
  git add -u -- .
  if git diff --cached --quiet --no-ext-diff; then
    printf '%s\n' 'Sem alterações para registrar; verificando a publicação da branch.'
  else
    [ "$?" -eq 1 ] || return 1
    git commit --quiet -m 'chore: Back up ai-docs'
  fi
  if ! git push --quiet --no-follow-tags --no-recurse-submodules -u origin "HEAD:refs/heads/$branch" >/dev/null 2>&1; then
    printf 'Não foi possível publicar a branch %s em origin. Confira o remoto e tente novamente.\n' "$branch" >&2
    return 1
  fi
  printf 'Backup publicado em origin (branch %s).\n' "$branch"
}

install() {
  if [ "$assume_yes" = false ]; then
    sh "$repository_dir/setup.sh" --list full
    confirm 'Reaplicar a instalação do ai-docs conforme o plano?' || return 1
  fi
  sh "$repository_dir/setup.sh" --install full --yes
}

main() {
  mode=
  for option in "$@"; do
    case "$option" in
      --yes) assume_yes=true ;;
      --light|--install|--backup|--help|-h)
        if [ -n "$mode" ]; then
          usage >&2
          return 2
        fi
        mode=$option
        ;;
      *) usage >&2; return 2 ;;
    esac
  done
  mode=${mode:---light}
  if [ "$assume_yes" = true ]; then
    case "$mode" in
      --install|--backup) ;;
      *) usage >&2; return 2 ;;
    esac
  fi
  case "$mode" in
    --light)
      sh "$repository_dir/setup.sh" --light
      ;;
    --install)
      install
      ;;
    --backup)
      backup
      ;;
    --help|-h)
      usage
      ;;
  esac
}

main "$@"
