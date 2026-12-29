#!/usr/bin/env bash
set -euo pipefail

K8S_MINOR="v1.36"   # uprav podľa: az aks get-versions -l <región> -o table

sudo apt-get update
sudo apt-get install -y curl gnupg lsb-release ca-certificates unzip jq git \
  pipx uidmap apt-transport-https
sudo install -m 0755 -d /etc/apt/keyrings

add_key () {  # $1=url  $2=cieľový súbor
  curl -fsSL "$1" | gpg --dearmor | sudo tee "$2" >/dev/null
}

# Azure CLI
add_key https://packages.microsoft.com/keys/microsoft.asc /etc/apt/keyrings/microsoft.gpg
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/microsoft.gpg] https://packages.microsoft.com/repos/azure-cli/ $(lsb_release -cs) main" \
  | sudo tee /etc/apt/sources.list.d/azure-cli.list >/dev/null

# HashiCorp (Terraform, Packer)
add_key https://apt.releases.hashicorp.com/gpg /etc/apt/keyrings/hashicorp.gpg
echo "deb [signed-by=/etc/apt/keyrings/hashicorp.gpg] https://apt.releases.hashicorp.com $(lsb_release -cs) main" \
  | sudo tee /etc/apt/sources.list.d/hashicorp.list >/dev/null

# kubectl
add_key "https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/Release.key" /etc/apt/keyrings/kubernetes.gpg
echo "deb [signed-by=/etc/apt/keyrings/kubernetes.gpg] https://pkgs.k8s.io/core:/stable:/${K8S_MINOR}/deb/ /" \
  | sudo tee /etc/apt/sources.list.d/kubernetes.list >/dev/null

# Helm
add_key https://packages.buildkite.com/helm-linux/helm-debian/gpgkey /etc/apt/keyrings/helm.gpg
echo "deb [signed-by=/etc/apt/keyrings/helm.gpg] https://packages.buildkite.com/helm-linux/helm-debian/any/ any main" \
  | sudo tee /etc/apt/sources.list.d/helm.list >/dev/null

# Trivy
add_key https://aquasecurity.github.io/trivy-repo/deb/public.key /etc/apt/keyrings/trivy.gpg
echo "deb [signed-by=/etc/apt/keyrings/trivy.gpg] https://aquasecurity.github.io/trivy-repo/deb generic main" \
  | sudo tee /etc/apt/sources.list.d/trivy.list >/dev/null

# Docker (oficiálny repo)
sudo curl -fsSL https://download.docker.com/linux/ubuntu/gpg -o /etc/apt/keyrings/docker.asc
echo "deb [arch=$(dpkg --print-architecture) signed-by=/etc/apt/keyrings/docker.asc] https://download.docker.com/linux/ubuntu $(lsb_release -cs) stable" \
  | sudo tee /etc/apt/sources.list.d/docker.list >/dev/null

sudo apt-get update
sudo apt-get install -y azure-cli terraform packer kubectl helm trivy \
  docker-ce docker-ce-cli containerd.io docker-ce-rootless-extras

# Zamknutie verzií: upgrade len vedome
sudo apt-mark hold azure-cli terraform packer kubectl helm trivy

# Rootless Docker (démon nebeží ako root)
sudo systemctl disable --now docker.service docker.socket
dockerd-rootless-setuptool.sh install
# Zámerne v jednoduchých úvodzovkách: $(id -u) sa má expandovať pri prihlásení, nie teraz.
# shellcheck disable=SC2016
grep -q DOCKER_HOST ~/.bashrc || \
  echo 'export DOCKER_HOST=unix:///run/user/$(id -u)/docker.sock' >> ~/.bashrc

# Python nástroje izolovane cez pipx
# Verzie musia sedieť s .github/workflows/ci.yml (job ansible-checks)
ANSIBLE_PKG_VERSION="14.0.0"
ANSIBLE_LINT_VERSION="26.11.1"

pipx install --force ansible-core
pipx inject --force ansible-core "ansible==${ANSIBLE_PKG_VERSION}"
pipx install --force --include-deps "ansible-lint==${ANSIBLE_LINT_VERSION}"
pipx inject --force ansible-lint "ansible==${ANSIBLE_PKG_VERSION}"
pipx install --force pre-commit
pipx ensurepath

# Záznam verzií pre reprodukovateľnosť
{
  az version -o tsv 2>/dev/null | head -1
  terraform -v | head -1; packer -v
  kubectl version --client | head -1; helm version --short
  trivy --version | head -1; ansible --version | head -1
} > ../docs/tool-versions.txt || true

echo ">>> Hotovo. Zatvor terminál a otvor nový."
