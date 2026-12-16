# neko3cs dotfiles

## インストール方法

### macOS

```sh
cd $HOME && git clone https://github.com/neko3cs/.dotfiles.git && cd $HOME/.dotfiles && zsh bootstrap_macOS.sh
```

### Fedora

```sh
sudo dnf install git && cd $HOME && git clone https://github.com/neko3cs/.dotfiles.git && cd $HOME/.dotfiles && bash bootstrap_fedora.sh
```

### Windows

Windowsには標準インストールされていないGitとPowerShell Coreをインストールする。

```pwsh
winget install --silent --exact --id Git.Git; winget install --silent --exact --id Microsoft.PowerShell
```

ここでGitのパスを通すためにターミナルを再起動する。以降はPowerShell Core 7.0以上を使う。ここで管理者権限で起動しておくとwinget向けUACダイアログが1回で済む。

```pwsh
cd $HOME && git clone https://github.com/neko3cs/.dotfiles.git && cd $HOME/.dotfiles && pwsh -f Bootstrap-Windows.ps1
```

## インストーラーリンク集

各リポジトリになかったり、公式から取ってきた方がいいやつ。

### macOS

| パッケージ名                                                                           | 補足                                                                   |
| -------------------------------------------------------------------------------------- | ---------------------------------------------------------------------- |
| [.NET SDK](https://dotnet.microsoft.com/ja-jp/download)                                | homebrewにもあるけど、旧バージョンも入れたいなら個別に入れたほうがいい |
| [Happy Hacking Keyboard - ダウンロード - PFU](https://happyhackingkb.com/jp/download/) | キーボードのドライバー更新など                                         |
| [ibisOffice](https://github.com/ibisjp/ibis-office/releases)                           | -                                                                      |
| [Logi Options+Plus](https://www.logicool.co.jp/ja-jp/software/logi-options-plus.html)  | -                                                                      |
| [PowerShell](https://github.com/PowerShell/PowerShell/releases)                        | homebrew版はdotnet formulaに依存するため、公式.pkgから入れる           |
| [VMWare Fusion](https://support.broadcom.com/group/ecx/downloads)                      | Broadcom Support Portalからダウンロード                                |
| [VOICEVOX](https://voicevox.hiroshiba.jp/)                                             |                                                                        |

### Windows

| パッケージ名                                                                                                                            | 補足                                                                         |
| --------------------------------------------------------------------------------------------------------------------------------------- | ---------------------------------------------------------------------------- |
| [.NET SDK](https://dotnet.microsoft.com/ja-jp/download)                                                                                 | VS Installerからインストールできるが、最新版がほしいなどの場合は個別に入れる |
| [Ctrl2cap - Windows Sysinternals - Microsoft Docs](https://docs.microsoft.com/en-us/sysinternals/downloads/ctrl2cap)                    | -                                                                            |
| [Logi Options+Plus](https://www.logicool.co.jp/ja-jp/software/logi-options-plus.html)                                                   | -                                                                            |
| [ULE4JIS/publish at master · dezz/ULE4JIS](https://github.com/dezz/ULE4JIS/tree/master/publish)                                         | -                                                                            |
| [VOICEVOX](https://voicevox.hiroshiba.jp/)                                                                                              |                                                                              |
| [カスタマイズ – かえうち](https://kaeuchi.jp/customize/)                                                                                | -                                                                            |
| [プログラミングフォント 白源 (はくげん／HackGen)](https://github.com/yuru7/HackGen)                                                     | -                                                                            |
| [プロセス エクスプローラー - Sysinternals - Microsoft Learn](https://learn.microsoft.com/ja-jp/sysinternals/downloads/process-explorer) | -                                                                            |
