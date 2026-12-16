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

## Grok Build Terminal UI

`.grok/config.toml` は `grok` のユーザー設定です。dotfiles の配備スクリプトが
`~/.grok/config.toml` に書き込みます。`GROK_HOME` を指定している場合は、その配下に書き込みます。
既存の Grok ユーザー設定がある場合は、配備前に必要な設定を控えてください。

- **macOS・Linux（WSL 内を含む）** は `auto` と Sandbox の `strict` を使用します。
  Sandbox のアクセス範囲は起動時に決まり、対話中の承認で広げることはできません。
  Linux では `strict` により `gh` や `git push` などの子プロセスの通信も制限されます。
  Sandbox を適用できない環境では、Grok が警告を出して制限なしで起動する場合があります。
- **Windows ネイティブ** は配備時に Sandbox を `off` にし、`auto` とコマンド・ファイルの権限ルールを使います。
  この構成では作業フォルダ外へのアクセスを OS レベルでは制限できません。
  Sandbox が必要な場合は、WSL 内に Grok Build を導入して Linux 側で配備します。

仕様は [Terminal UI の設定](https://docs.grok.com/build/settings)、
[Terminal UI の Sandbox](https://docs.grok.com/build/features/sandbox)、
[Sandbox の対応環境](https://github.com/xai-org/grok-build/blob/main/crates/codegen/xai-grok-pager/docs/user-guide/18-sandbox.md#platform-support)を参照してください。

## Grok Build GUI（Agents Window／旧 Cursor）

このリポジトリを GUI で開くと、[`.cursor/permissions.json`](.cursor/permissions.json) と
[`.cursor/sandbox.json`](.cursor/sandbox.json) がワークスペース設定として読み込まれます。
全ワークスペースで使う場合の配置先は `~/.cursor/` です。GUI の
**Settings → Agents → Execution and Approvals** で **Auto-review** を選択します。
実行モードはアプリ側で切り替えます。ユーザー側とワークスペース側の許可リストは結合されます。
[GUI の権限設定](https://docs.grok.com/build/agents-window/reference/permissions) ·
[GUI の実行モード](https://docs.grok.com/build/agents-window/agent/security/run-modes)

| 方針 | GUI での扱い |
| --- | --- |
| 確認を省くコマンド | `terminalAllowlist` にローカルの Git 照会だけを登録します。一致するコマンドは Sandbox 外で実行されるため、`git commit`、`git push`、`gh`、ビルドコマンドはここから外しています。 |
| 禁止・要確認のコマンド | `beforeShellExecution` は禁止対象に `deny`、要確認の操作に `ask` を返す設定です。連結したコマンドに両方が含まれる場合は `deny` が優先されます。`autoRun.block_instructions` は分類器への補足です。 |
| ワークスペースの外へのアクセス | `workspace_readwrite` と `readBoundary: "workspace"` で、Sandbox 内はワークスペースを中心に読み書きし、Agent の範囲外の読み取りは確認します。読み取り境界は GUI 3.23 以降が対象です。フックも作業ディレクトリと Sandbox の有無を確認します。 |
| ネットワーク | Sandbox 内の既定を `deny` にします。許可リストや Auto-review により Sandbox 外で実行されるコマンドには、この設定による制限はかかりません。 |
| 機密ファイル | フックはコマンドに明示された機密パスを拒否します。Agent の直接アクセスの除外には `.cursorignore` が使えます。実行されたプログラムや MCP からのアクセスも制限する場合は、実行環境側でファイルを隔離します。 |
| Windows ネイティブ | macOS・Linux と同等のシェルのファイルシステム隔離は前提にしません。Sandbox 外では、登録済みの読み取り専用 Git 照会の基本形を除き、フックが承認を求めます。 |

[GUI の実行モード](https://docs.grok.com/build/agents-window/agent/security/run-modes) ·
[GUI の Sandbox 設定](https://docs.grok.com/build/agents-window/reference/sandbox) ·
[GUI のフック](https://docs.grok.com/build/agents-window/hooks) ·
[除外ファイルの仕様](https://docs.grok.com/build/agents-window/reference/ignore-file) ·
[Windows の Sandbox に関する公式サポート](https://forum.cursor.com/t/cursor-can-only-access-terminal-with-legacy-terminal-tool-on/165059)

[フック設定](.cursor/hooks.json) はワークスペースのルートから
[Python スクリプト](.cursor/hooks/before-shell.py) を `uv run --no-project` で起動します。
GUI を起動した環境の `PATH` に `uv` が必要です。`failClosed` を有効にしているため、
フックを起動できない場合やタイムアウトした場合はシェル実行を止めます。

Windows の Agents Window 3.35.4 で、ワーカーが設定を読み込んだことを確認しました。
`git clean -n` は Auto-review のポリシーで止まり、`git -c alias.hook-check=status status --short`
は承認画面なしで実行されました。どちらもログからフックの呼び出しや戻り値を確認できていません。
Windows GUI での強制拒否・必須承認は、このフックに依存しないでください。
[Grok Build 3.34.23 で報告された関連事象](https://forum.cursor.com/t/cursor-support-before-shellexecution-deny-not-enforced/180747/13)

判定対象は GUI がフックに渡すコマンド文字列です。フックはコマンドを実行せず、
変数展開・実行ファイルの別名・スクリプトやツールの内部処理を完全には追跡できません。
Shell ツールを通らない MCP、Agent の直接のファイル操作、人が端末に入力する操作は、
このフックの対象外です。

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
