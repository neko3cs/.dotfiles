#Requires -Version 7.0
Set-StrictMode -Version Latest

if ($IsWindows)
{
    $GrokConfigDir = "$HOME/.grok"
    if ($env:GROK_HOME)
    {
        $GrokConfigDir = $env:GROK_HOME
    }
    $CursorPluginDir = "$HOME/.cursor/plugins/local/dotfiles-global-rules"

    # symlink の親ディレクトリが無いと New-Item が失敗するため先に作る
    $Dirs = @(
      "$HOME/.claude",
      "$HOME/.codex/rules",
      "$GrokConfigDir/rules",
      "$CursorPluginDir/.cursor-plugin",
      "$CursorPluginDir/rules",
      "$HOME/.copilot",
      "$HOME/.gemini/config",
      "$HOME/.gemini/antigravity-cli",
      "$HOME/.starship",
      "$HOME/.config/bat"
    )
    foreach ($Dir in $Dirs)
    {
        New-Item -ItemType Directory -Force -Path $Dir | Out-Null
    }

    New-Item -ItemType File -Force -Path $PROFILE | Out-Null
    Copy-Item -Force -Path $PSScriptRoot\.config\powershell\Microsoft.PowerShell_profile.ps1 -Destination $PROFILE | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.gitconfig -Value $PSScriptRoot\.gitconfig | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.claude/settings.json -Value $PSScriptRoot\.claude\settings.json | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.claude/CLAUDE.md -Value $PSScriptRoot\AGENTS.global.md | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.codex/AGENTS.md -Value $PSScriptRoot\AGENTS.global.md | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.codex/hooks.json -Value $PSScriptRoot\.codex\hooks.json | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.codex/rules/custom.rules -Value $PSScriptRoot\.codex\rules\custom.rules | Out-Null
    Copy-Item -Force -Path $PSScriptRoot\.codex\config.toml -Destination $HOME/.codex/config.toml | Out-Null
    # Windows ネイティブでは Grok の OS レベル Sandbox を使えない。
    $GrokConfig = Get-Content -Raw -LiteralPath "$PSScriptRoot/.grok/config.toml" -ErrorAction Stop
    $GrokConfig -creplace '(?m)^profile = "workspace"(?=\r?$)', 'profile = "off"' |
        Set-Content -LiteralPath (Join-Path $GrokConfigDir 'config.toml') -Encoding utf8 -NoNewline -ErrorAction Stop
    New-Item -ItemType SymbolicLink -Force -Path "$GrokConfigDir/rules/agents-global.md" -Value "$PSScriptRoot/AGENTS.global.md" | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.cursor/permissions.json -Value $PSScriptRoot\.cursor\permissions.json | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.cursor/sandbox.json -Value $PSScriptRoot\.cursor\sandbox.json | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path "$CursorPluginDir/.cursor-plugin/plugin.json" -Value "$PSScriptRoot/.cursor/plugins/local/dotfiles-global-rules/.cursor-plugin/plugin.json" | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path "$CursorPluginDir/rules/agents-global.mdc" -Value "$PSScriptRoot/AGENTS.global.md" | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.copilot/settings.json -Value $PSScriptRoot\.copilot\settings.json | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.copilot/copilot-instructions.md -Value $PSScriptRoot\AGENTS.global.md | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.gemini/GEMINI.md -Value $PSScriptRoot\AGENTS.global.md | Out-Null
    Copy-Item -Force -Path $PSScriptRoot\.gemini\config\config.json -Destination $HOME/.gemini/config/config.json | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.gemini/config/skills.json -Value $PSScriptRoot\.gemini\config\skills.json | Out-Null
    Copy-Item -Force -Path $PSScriptRoot\.gemini\antigravity-cli\settings.json -Destination $HOME/.gemini/antigravity-cli/settings.json | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.starship/starship.toml -Value $PSScriptRoot\.starship\starship.toml | Out-Null
    New-Item -ItemType SymbolicLink -Force -Path $HOME/.config/bat/config -Value $PSScriptRoot\.config\bat\config | Out-Null
} elseif ($IsMacOS)
{
    # macOS のメインシェルは zsh。pwsh は補助用途なのでプロファイルのみ配置する
    Copy-Item -Force -Path $PSScriptRoot\.config\powershell\Microsoft.PowerShell_profile.ps1 -Destination $PROFILE | Out-Null
}
