#!/usr/bin/env bash
set -e

SCRIPT_ROOT="$(cd "$(dirname "$0")" && pwd)"

activate_fedora() {
  # 日本語ロケールのインストール
  sudo dnf install -y langpacks-ja glibc-langpack-ja
  # ロケールの設定
  if command -v localectl > /dev/null; then
    sudo localectl set-locale LANG=ja_JP.UTF-8
  else
    export LANG=ja_JP.UTF-8
  fi
  # タイムゾーンの設定
  if command -v timedatectl > /dev/null; then
    sudo timedatectl set-timezone Asia/Tokyo
  else
    sudo ln -sf /usr/share/zoneinfo/Asia/Tokyo /etc/localtime
  fi
  # 日本語マニュアル
  sudo dnf install -y man-pages-ja
  # /usr/localの所有者を現在のユーザーに変更
  sudo chown -R $(whoami) /usr/local
}
add_dnf_repositories() {
  # Microsoft Repository
  if ! rpm -q packages-microsoft-prod > /dev/null 2>&1; then
    curl -sSL -O https://packages.microsoft.com/config/rhel/9/packages-microsoft-prod.rpm
    sudo rpm -i packages-microsoft-prod.rpm
    rm packages-microsoft-prod.rpm
  fi
  # zsh-completions Repository
  sudo dnf copr enable -y clarlok/zsh-users
  # lazygit Repository
  sudo dnf copr enable -y dejan/lazygit
  # HashiCorp Repository
  sudo dnf install -y dnf-plugins-core
  sudo dnf config-manager addrepo --overwrite --from-repofile=https://rpm.releases.hashicorp.com/fedora/hashicorp.repo
}
install_aws_cli() {
  if command -v aws > /dev/null 2>&1; then
    return
  fi
  local work_dir="$(mktemp -d)"
  curl "https://awscli.amazonaws.com/awscli-exe-linux-x86_64.zip" -o "$work_dir/awscliv2.zip"
  unzip -q -d "$work_dir" "$work_dir/awscliv2.zip"
  sudo "$work_dir/aws/install"
  sudo rm -rf "$work_dir"
}
install_docker() {
  sudo dnf remove -y docker docker-client docker-client-latest docker-common docker-latest docker-latest-logrotate \
                    docker-logrotate docker-selinux docker-engine-selinux docker-engine
  sudo dnf config-manager addrepo --overwrite --from-repofile https://download.docker.com/linux/fedora/docker-ce.repo
  sudo dnf install -y docker-ce docker-ce-cli containerd.io docker-buildx-plugin docker-compose-plugin
  sudo usermod -aG docker $USER
  sudo systemctl enable --now docker
}
install_pyenv() {
  sudo dnf install -y make gcc patch zlib-devel bzip2-devel readline-devel sqlite-devel \
                      openssl-devel tk-devel libffi-devel xz-devel libnsl2-devel
  if [[ -d "$HOME/.pyenv" ]]; then
    return
  fi
  curl https://pyenv.run | bash
}
install_starship() {
  sudo curl -sS https://starship.rs/install.sh | sh -s -- --yes
}
install_gcm() {
  if [[ -n "$WSL_DISTRO_NAME" ]]; then
    # WSL には dbus/keyring が無く secretservice が使えないため、
    # Windows 側の Git (Git.Git winget パッケージ) に同梱された GCM に interop 経由で委譲する。
    # .gitconfig の `helper = manager` が PATH 上のこのラッパーを `git-credential-manager` として解決する。
    mkdir -p "$HOME/.local/bin"
    cat > "$HOME/.local/bin/git-credential-manager" <<'EOF'
#!/usr/bin/env bash
exec "/mnt/c/Program Files/Git/mingw64/bin/git-credential-manager.exe" "$@"
EOF
    chmod +x "$HOME/.local/bin/git-credential-manager"
  else
    # ネイティブ Fedora: 公式 RPM が無いため .NET tool として導入する
    sudo dnf install -y libsecret
    dotnet tool install --global git-credential-manager
    git-credential-manager configure
    # Linux は認証情報の保存先を明示指定する必要がある(macOS/Windows は既定のストアを使う)
    git config --file "$HOME/.gitconfig.local" credential.credentialStore secretservice
  fi
}
install_claudecode() {
  sudo tee /etc/yum.repos.d/claude-code.repo <<'EOF'
[claude-code]
name=Claude Code
baseurl=https://downloads.claude.ai/claude-code/rpm/stable
enabled=1
gpgcheck=1
gpgkey=https://downloads.claude.ai/keys/claude-code.asc
EOF
  sudo dnf install -y claude-code
}
install_codex() {
  # インストール後の起動確認を省略し、bootstrap の後続処理を続ける。
  curl -fsSL https://chatgpt.com/codex/install.sh | CODEX_NON_INTERACTIVE=1 sh
}
install_go_tools() {
  if ! command -v go > /dev/null 2>&1; then
    echo "go is not installed. Skipping go-tools.txt."
    return
  fi
  cat "$SCRIPT_ROOT/go-tools.txt" | xargs -r -L 1 go install
}
install_dotnet_tools() {
  if ! command -v dotnet > /dev/null 2>&1; then
    echo "dotnet is not installed. Skipping dotnet-tools.txt."
    return
  fi
  cat "$SCRIPT_ROOT/dotnet-tools.txt" | xargs -r -L 1 dotnet tool update --global
}
install_cargo_tools() {
  if ! command -v cargo > /dev/null 2>&1; then
    echo "cargo is not installed. Skipping cargo-tools.txt."
    return
  fi
  cat "$SCRIPT_ROOT/cargo-tools.txt" | xargs -r -L 1 cargo install --locked
}
install_agent_skills() {
  if ! command -v npx > /dev/null 2>&1; then
    echo "npx is not installed. Skipping agent-skills.txt."
    return
  fi
  cat "$SCRIPT_ROOT/agent-skills.txt" | xargs -r -L 1 npx --yes skills add -g -y
}

sudo dnf update -y

activate_fedora
add_dnf_repositories
sudo dnf clean all
sudo dnf makecache -y
sudo dnf upgrade -y
sudo dnf group install -y development-tools
sudo dnf install -y $(cat $SCRIPT_ROOT/dnf-packages.txt)
zsh $SCRIPT_ROOT/set_dotfiles.sh
install_aws_cli
install_docker
install_pyenv
install_starship
install_gcm
install_claudecode
install_codex
install_go_tools
install_dotnet_tools
install_cargo_tools
install_agent_skills
zsh $SCRIPT_ROOT/set_completions.sh
/usr/bin/pwsh -File $SCRIPT_ROOT/Set-Completions.ps1

sudo dnf autoremove -y
sudo dnf clean all
