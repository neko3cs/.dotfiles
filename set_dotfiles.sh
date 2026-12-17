#!/usr/bin/env zsh

SCRIPT_ROOT="$(cd "$(dirname "$0")" && pwd)"

# 設定ファイルは配置先と同じフォルダ構成でリポジトリに置いてある。
# 例外は AGENTS.global.md (複数の配置先があるため単一のミラーパスに置けない)。

# .zshrc
ln -sf $SCRIPT_ROOT/.zshrc $HOME/.zshrc
source $HOME/.zshrc
# pwsh
mkdir -p $HOME/.config/powershell
cp -f $SCRIPT_ROOT/.config/powershell/Microsoft.PowerShell_profile.ps1 $HOME/.config/powershell/Microsoft.PowerShell_profile.ps1
# starship
mkdir -p $HOME/.starship
ln -sf $SCRIPT_ROOT/.starship/starship.toml $HOME/.starship/starship.toml
# ghostty
mkdir -p $HOME/.config/ghostty
ln -sf $SCRIPT_ROOT/.config/ghostty/config $HOME/.config/ghostty/config
# bat
mkdir -p $HOME/.config/bat
ln -sf $SCRIPT_ROOT/.config/bat/config $HOME/.config/bat/config
# neovim init.lua
mkdir -p $HOME/.config/nvim
ln -sf $SCRIPT_ROOT/.config/nvim/init.lua $HOME/.config/nvim/init.lua
# claude code
mkdir -p $HOME/.claude
ln -sf $SCRIPT_ROOT/.claude/settings.json $HOME/.claude/settings.json
ln -sf $SCRIPT_ROOT/AGENTS.global.md $HOME/.claude/CLAUDE.md
# codex
mkdir -p $HOME/.codex/rules
ln -sf $SCRIPT_ROOT/AGENTS.global.md $HOME/.codex/AGENTS.md
ln -sf $SCRIPT_ROOT/.codex/hooks.json $HOME/.codex/hooks.json
ln -sf $SCRIPT_ROOT/.codex/rules/custom.rules $HOME/.codex/rules/custom.rules
cp -f $SCRIPT_ROOT/.codex/config.toml $HOME/.codex/config.toml
# Grok Build Terminal UI
GROK_CONFIG_DIR="${GROK_HOME:-$HOME/.grok}"
mkdir -p "$GROK_CONFIG_DIR/rules"
cp -f "$SCRIPT_ROOT/.grok/config.toml" "$GROK_CONFIG_DIR/config.toml"
ln -sf "$SCRIPT_ROOT/AGENTS.global.md" "$GROK_CONFIG_DIR/rules/agents-global.md"
# Grok Build GUI (Cursor)
CURSOR_PLUGIN_DIR="$HOME/.cursor/plugins/local/dotfiles-global-rules"
mkdir -p "$CURSOR_PLUGIN_DIR/.cursor-plugin" "$CURSOR_PLUGIN_DIR/rules"
ln -sf $SCRIPT_ROOT/.cursor/permissions.json $HOME/.cursor/permissions.json
ln -sf $SCRIPT_ROOT/.cursor/sandbox.json $HOME/.cursor/sandbox.json
ln -sf "$SCRIPT_ROOT/.cursor/plugins/local/dotfiles-global-rules/.cursor-plugin/plugin.json" "$CURSOR_PLUGIN_DIR/.cursor-plugin/plugin.json"
ln -sf "$SCRIPT_ROOT/AGENTS.global.md" "$CURSOR_PLUGIN_DIR/rules/agents-global.mdc"
# GitHub Copilot
mkdir -p $HOME/.copilot
ln -sf $SCRIPT_ROOT/.copilot/settings.json $HOME/.copilot/settings.json
ln -sf $SCRIPT_ROOT/AGENTS.global.md $HOME/.copilot/copilot-instructions.md
# gemini (Antigravity)
mkdir -p $HOME/.gemini/config $HOME/.gemini/antigravity-cli
ln -sf $SCRIPT_ROOT/AGENTS.global.md $HOME/.gemini/GEMINI.md
cp -f $SCRIPT_ROOT/.gemini/config/config.json $HOME/.gemini/config/config.json
ln -sf $SCRIPT_ROOT/.gemini/config/skills.json $HOME/.gemini/config/skills.json
cp -f $SCRIPT_ROOT/.gemini/antigravity-cli/settings.json $HOME/.gemini/antigravity-cli/settings.json
# .gitconfig
ln -sf $SCRIPT_ROOT/.gitconfig $HOME/.gitconfig
# Homebrew
ln -sf $SCRIPT_ROOT/Brewfile $HOME/Brewfile
