#!/usr/bin/env zsh
set -e

SCRIPT_ROOT="$(cd "$(dirname "$0")" && pwd)"

function set_macOS_defaults() {
  # General: 外観モードをライトモード固定に設定
  defaults write NSGlobalDomain AppleInterfaceStyleSwitchesAutomatically -bool false
  defaults delete NSGlobalDomain AppleInterfaceStyle 2>/dev/null || true
  # General: 全ての拡張子を表示
  defaults write NSGlobalDomain AppleShowAllExtensions -bool true
  # General: フルキーボードアクセスを有効化 (Tabキーですべてのコントロールを選択可能に)
  defaults write NSGlobalDomain AppleKeyboardUIMode -int 3
  # General: 自動入力（大文字化）を無効化
  defaults write NSGlobalDomain NSAutomaticCapitalizationEnabled -bool false
  # General: スマートダッシュ（ダッシュの自動置換）を無効化
  defaults write NSGlobalDomain NSAutomaticDashSubstitutionEnabled -bool false
  # General: ピリオドの自動置換を無効化
  defaults write NSGlobalDomain NSAutomaticPeriodSubstitutionEnabled -bool false
  # General: スマートクオート（引用符の自動置換）を無効化
  defaults write NSGlobalDomain NSAutomaticQuoteSubstitutionEnabled -bool false
  # General: スペルの自動修正を無効化
  defaults write NSGlobalDomain NSAutomaticSpellingCorrectionEnabled -bool false

  # Keyboard: F1〜F12を標準のファンクションキーとして使用
  defaults write NSGlobalDomain com.apple.keyboard.fnState -bool true
  # Keyboard: Fn / 地球儀キーの動作を「入力ソースを変更」に設定
  defaults write com.apple.HIToolbox AppleFnUsageType -int 1
  # Keyboard: Caps Lock を Control キーにリマップ
  defaults -currentHost write NSGlobalDomain com.apple.keyboard.modifiermapping.0-0-0 -array '<dict><key>HIDKeyboardModifierMappingSrc</key><integer>30064771129</integer><key>HIDKeyboardModifierMappingDst</key><integer>30064771300</integer></dict>'

  # Kotoeri: ライブ変換を有効化
  defaults write com.apple.inputmethod.Kotoeri JIMPrefLiveConversionKey -bool true
  # Kotoeri: ¥キーでバックスラッシュを入力
  defaults write com.apple.inputmethod.Kotoeri JIMPrefCharacterForYenKey -int 1
  # Kotoeri: 日本語入力の自動修正を無効化
  defaults write com.apple.inputmethod.Kotoeri JIMPrefAutocorrectionKey -bool false

  # Finder: デフォルトの表示方式をカラム表示にする
  defaults write com.apple.finder FXPreferredViewStyle -string "clmv"
  # Finder: 新規ウィンドウでホームフォルダを開く
  defaults write com.apple.finder NewWindowTarget -string "PfHm"
  # Finder: フォルダを常に先頭に表示
  defaults write com.apple.finder _FXSortFoldersFirst -bool true
  # Finder: デスクトップでもフォルダを常に先頭に表示
  defaults write com.apple.finder _FXSortFoldersFirstOnDesktop -bool true
  # Finder: 検索時にデフォルトで「この Mac」を検索
  defaults write com.apple.finder FXDefaultSearchScope -string "SCev"
  # Finder: 30日後にゴミ箱を空にする
  defaults write com.apple.finder FXRemoveOldTrashItems -bool true
  # Finder: ファイルの拡張子変更時の警告を無効化
  defaults write com.apple.finder FXEnableExtensionChangeWarning -bool false

  # Dock: 自動的に隠す
  defaults write com.apple.dock autohide -bool true
  # Dock: 最近使ったアプリケーションを表示しない
  defaults write com.apple.dock show-recents -bool false
  # Dock: ウィンドウをアプリケーションアイコンに最小化
  defaults write com.apple.dock minimize-to-application -bool true
  # Dock: アイコンサイズを設定
  defaults write com.apple.dock tilesize -int 66
  # Dock: 最新の使用状況に基づいて操作スペースを自動的に並べ替えない
  defaults write com.apple.dock mru-spaces -bool false
  # Dock: ホットコーナー（左上: Launchpad、右下: 無効）
  defaults write com.apple.dock wvous-tl-corner -int 11
  defaults write com.apple.dock wvous-tl-modifier -int 0
  defaults write com.apple.dock wvous-br-corner -int 1
  defaults write com.apple.dock wvous-br-modifier -int 0

  # Trackpad / Mouse: タップでクリックを有効化
  defaults write com.apple.AppleMultitouchTrackpad Clicking -bool true
  # Trackpad / Mouse: Bluetoothトラックパッドでもタップでクリックを有効化
  defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad Clicking -bool true
  # Trackpad / Mouse: マウスのタップ挙動を設定
  defaults -currentHost write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
  # Trackpad / Mouse: システム全体でタップでクリックを有効化
  defaults write NSGlobalDomain com.apple.mouse.tapBehavior -int 1
  # Trackpad / Mouse: 3本指でのドラッグを有効化
  defaults write com.apple.AppleMultitouchTrackpad TrackpadThreeFingerDrag -bool true
  # Trackpad / Mouse: Bluetoothトラックパッドでも3本指ドラッグを有効化
  defaults write com.apple.driver.AppleBluetoothMultitouch.trackpad TrackpadThreeFingerDrag -bool true
  # Trackpad / Mouse: トラックパッド・マウスの軌跡の速さを設定
  defaults write NSGlobalDomain com.apple.trackpad.scaling -float 3
  defaults write NSGlobalDomain com.apple.mouse.scaling -float 3

  # WindowManager: 壁紙をクリックしてデスクトップを表示を無効化
  defaults write com.apple.WindowManager EnableStandardClickToShowDesktop -bool false
  # WindowManager: タイル表示されたウィンドウの余白を無効化
  defaults write com.apple.WindowManager EnableTiledWindowMargins -bool false

  # Control Center: メニューバーに Bluetooth / AirDrop / Time Machine を表示し、Siri を非表示
  defaults -currentHost write com.apple.controlcenter Bluetooth -int 2
  defaults -currentHost write com.apple.controlcenter AirDrop -int 2
  defaults -currentHost write com.apple.controlcenter TimeMachine -int 2
  defaults -currentHost write com.apple.controlcenter Siri -int 8

  # Desktop Services: ネットワークドライブで .DS_Store を作成しない
  defaults write com.apple.desktopservices DSDontWriteNetworkStores -bool true
  # Desktop Services: USBドライブで .DS_Store を作成しない
  defaults write com.apple.desktopservices DSDontWriteUSBStores -bool true

  echo "Done. Please restart."
}
function install_homebrew() {
  if ! command -v brew >/dev/null 2>&1; then
    /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
    eval "$(/usr/local/bin/brew shellenv)"
  fi
}
function install_go_tools() {
  if ! command -v go >/dev/null 2>&1; then
    echo "go is not installed. Skipping go-tools.txt."
    return
  fi
  cat "$SCRIPT_ROOT/go-tools.txt" | xargs -r -L 1 go install
}
function install_dotnet_tools() {
  if ! command -v dotnet >/dev/null 2>&1; then
    echo "dotnet is not installed. Skipping dotnet-tools.txt."
    return
  fi
  cat "$SCRIPT_ROOT/dotnet-tools.txt" | xargs -r -L 1 dotnet tool update --global
}
function install_cargo_tools() {
  if ! command -v cargo >/dev/null 2>&1; then
    echo "cargo is not installed. Skipping cargo-tools.txt."
    return
  fi
  cat "$SCRIPT_ROOT/cargo-tools.txt" | xargs -r -L 1 cargo install --locked
}
function install_agent_skills() {
  if ! command -v npx >/dev/null 2>&1; then
    echo "npx is not installed. Skipping agent-skills.txt."
    return
  fi
  cat "$SCRIPT_ROOT/agent-skills.txt" | xargs -r -L 1 npx --yes skills add -g -y
}

softwareupdate --install

set_macOS_defaults
install_homebrew
brew update
brew upgrade
brew bundle --file=$SCRIPT_ROOT/Brewfile
brew autoremove
brew cleanup
brew doctor
zsh $SCRIPT_ROOT/set_dotfiles.sh
install_go_tools
install_dotnet_tools
install_cargo_tools
install_agent_skills
zsh $SCRIPT_ROOT/set_completions.sh
pwsh -File $SCRIPT_ROOT/Set-Completions.ps1
