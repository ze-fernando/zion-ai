#!/bin/sh

set +x
set -eu
umask 077
GH_HOST=github.com
export GH_HOST
unset GH_DEBUG

runner_dir=/var/lib/ai-docs-runner
runner_user=ai-docs-runner
organization=Zion-codes

if [ "$(uname -s)" != Linux ]; then
  printf 'Runner: instalação automática disponível apenas no Linux. Nenhum runner instalado.\n'
  exit 0
fi

if [ "$(id -u)" = 0 ]; then
  printf 'Execute o setup como usuário comum; sudo será usado apenas nas etapas do serviço.\n' >&2
  exit 1
fi

case "$(uname -m)" in
  x86_64) architecture=x64 ;;
  aarch64 | arm64) architecture=arm64 ;;
  *) printf 'Arquitetura não suportada pelo setup do runner.\n' >&2; exit 1 ;;
esac

for command in gh sudo curl sha256sum tar systemctl docker; do
  if ! command -v "$command" > /dev/null 2>&1; then
    printf 'Runner: comando obrigatório ausente: %s. Instale-o e execute o setup novamente.\n' "$command" >&2
    exit 1
  fi
done

if [ "$(gh api user --jq .login)" != ze-fernando ]; then
  printf 'Autentique o gh em github.com como ze-fernando, com permissão administrativa de runners em Zion-codes.\n' >&2
  exit 1
fi

safe_group=$(gh api "orgs/$organization/actions/runner-groups" --jq '.runner_groups[] | select(.default == true and .allows_public_repositories == false and (.visibility == "private" or .visibility == "selected" or .visibility == "all")) | .visibility')
case "$safe_group" in
  private | selected | all) ;;
  *) printf 'Restrinja o grupo Default da organização a repositórios privados ou selecionados, sem acesso a repositórios públicos.\n' >&2; exit 1 ;;
esac

if ! id -u "$runner_user" > /dev/null 2>&1; then
  sudo useradd --system --user-group --create-home --home-dir "$runner_dir" --shell /usr/bin/nologin "$runner_user"
fi
sudo usermod -a -G docker "$runner_user"
if ! sudo -u "$runner_user" docker info > /dev/null 2>&1; then
  printf 'Docker indisponível para a conta dedicada do runner. Verifique o daemon e o grupo docker.\n' >&2
  exit 1
fi

if sudo test -f "$runner_dir/.runner"; then
  if ! sudo grep -Fq '"gitHubUrl": "https://github.com/Zion-codes"' "$runner_dir/.runner"; then
    printf 'O runner existente não pertence à organização esperada. Nenhum registro foi substituído.\n' >&2
    exit 1
  fi
else
  metadata=$(gh api "orgs/$organization/actions/runners/downloads" --jq ".[] | select(.os == \"linux\" and .architecture == \"$architecture\") | [.download_url, .sha256_checksum] | @tsv")
  download_url=$(printf '%s\n' "$metadata" | cut -f1)
  checksum=$(printf '%s\n' "$metadata" | cut -f2)
  case "$download_url" in
    https://github.com/actions/runner/releases/download/v*/actions-runner-linux-"$architecture"-*.tar.gz) ;;
    *) printf 'URL oficial do runner ausente ou inválida.\n' >&2; exit 1 ;;
  esac
  case "$checksum" in
    '' | *[!a-fA-F0-9]*) printf 'Checksum oficial ausente ou inválido.\n' >&2; exit 1 ;;
  esac
  if [ "${#checksum}" -ne 64 ]; then
    printf 'Checksum SHA-256 inválido.\n' >&2
    exit 1
  fi

  staging_dir=$(mktemp -d)
  trap 'rm -rf "$staging_dir"' EXIT
  curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' --tlsv1.2 --connect-timeout 15 --max-time 300 "$download_url" --output "$staging_dir/runner.tar.gz"
  printf '%s  %s\n' "$checksum" "$staging_dir/runner.tar.gz" | sha256sum --check --status
  sudo install -d -o "$runner_user" -g "$runner_user" -m 700 "$runner_dir"
  sudo install -o "$runner_user" -g "$runner_user" -m 600 "$staging_dir/runner.tar.gz" "$runner_dir/runner.tar.gz"
  sudo -u "$runner_user" tar -xzf "$runner_dir/runner.tar.gz" -C "$runner_dir"
  sudo -u "$runner_user" rm "$runner_dir/runner.tar.gz"
  sudo chmod 700 "$runner_dir"

  ACTIONS_RUNNER_INPUT_TOKEN=$(gh api --method POST "orgs/$organization/actions/runners/registration-token" --jq .token 2>/dev/null)
  if [ -z "$ACTIONS_RUNNER_INPUT_TOKEN" ] || [ "$ACTIONS_RUNNER_INPUT_TOKEN" = null ]; then
    printf 'Não foi possível obter o token temporário de registro.\n' >&2
    exit 1
  fi
  export ACTIONS_RUNNER_INPUT_TOKEN
  if ! sudo --preserve-env=ACTIONS_RUNNER_INPUT_TOKEN -u "$runner_user" "$runner_dir/config.sh" --unattended --url "https://github.com/$organization" --name "zion-$(uname -n)" --runnergroup Default --labels ai-docs --work _work > /dev/null 2>&1; then
    unset ACTIONS_RUNNER_INPUT_TOKEN
    printf 'Falha no registro do runner. Verifique permissões, conectividade e dependências exigidas pelo GitHub Runner no CachyOS.\n' >&2
    exit 1
  fi
  unset ACTIONS_RUNNER_INPUT_TOKEN
fi

run_service() {
  sudo sh -c 'cd /var/lib/ai-docs-runner && ./svc.sh "$@"' sh "$@"
}

if ! sudo test -f "$runner_dir/.service"; then
  run_service install "$runner_user"
fi
run_service start
run_service status
printf 'Runner da organização Zion-codes instalado e serviço validado.\n'
