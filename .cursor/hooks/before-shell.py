"""Classify an Agents Window shell request without running it."""

import json
from pathlib import Path
import re
import sys


# Keep quoted words together. Treat shell separators and group starts as
# command boundaries so a denial takes precedence anywhere in a command chain.
TOKEN = re.compile(
    r"""(?P<boundary>[\n;|&(){}]+)|(?P<word>(?:"(?:\\.|[^"\\])*"|'[^']*'|[^\s;|&(){}"'])+)"""
)
ASSIGNMENT = re.compile(r"[A-Za-z_]\w*=")
PROTECTED_PATH = re.compile(
    r"""(?:^|[/\s"'=<>])(?:\.env[^/\s"';|&<>]*|credentials\.json|secrets)(?=$|[/\s"';|&<>])""",
    re.IGNORECASE,
)
PROTECTED_PATH_MESSAGE = "コマンドに機密ファイルまたは機密ディレクトリが指定されています。"

SHELLS = {"bash", "sh", "zsh", "fish", "dash", "ksh", "pwsh", "powershell", "cmd", "wsl"}
SHELL_COMMAND_FLAGS = {"-c", "-lc", "-cl", "-command", "-commandwithargs", "/c", "/k", "--exec", "-e"}
WRAPPERS = {"sudo", "doas", "env", "command", "exec", "time", "nohup", "nice", "timeout", "xargs", "call"}
DYNAMIC_COMMANDS = {
    "eval", "source", ".", "invoke-expression", "iex", "start-process", "saps",
    "set-alias", "new-alias", "invoke-command", "icm",
}
CONTROL_WORDS = {"if", "then", "elif", "else", "do", "while", "until", "!", "@"}
GIT_VALUE_OPTIONS = {"-c", "-C", "--git-dir", "--work-tree", "--namespace", "--config-env"}
GH_VALUE_OPTIONS = {"-R", "--repo", "--hostname"}
TOOL_VALUE_OPTIONS = {
    "docker": {"-H", "--host", "-c", "--context", "--config", "--log-level"},
    "terraform": {"-chdir"},
    "npm": {"--prefix", "--registry", "--location", "--workspace", "-w"},
    "pnpm": {"--dir", "-C", "--filter", "-F"},
    "uv": {"--directory", "--project"},
}
GLOBAL_FLAGS = {"-g", "--global"}
SYSTEM_PYTHON_FLAGS = {"--user", "--system", "--break-system-packages"}
POLICY_TOOLS = {
    "gws", "mail", "mailx", "sendmail", "git", "gh", "curl", "invoke-webrequest",
    "invoke-restmethod", "iwr", "irm", "terraform", "docker", "aws", "gcloud", "az",
    "npm", "brew", "winget", "cargo", "dotnet", "uv", "pip", "pip3",
}
SAFE_OUTSIDE_SANDBOX = {
    ("git", "status"),
    ("git", "ls-files"),
    ("git", "rev-parse", "--show-toplevel"),
}


def executable(word):
    return re.sub(r"\.(?:exe|cmd|bat|ps1)$", "", word.replace("\\", "/").rsplit("/", 1)[-1].lower())


def subcommands(arguments, value_options=()):
    """Return positional words, consuming known options that take a value."""
    words = []
    remaining = iter(arguments)
    for word in remaining:
        if word in value_options:
            next(remaining, None)
        elif not word.startswith("-"):
            words.append(word.lower())
    return words


def has_option(arguments, names):
    return any(word.split("=", 1)[0].lower() in names for word in arguments)


def http_delete(arguments, short, long):
    for index, word in enumerate(arguments):
        option, separator, value = word.partition("=")
        if long == "-method" and not separator:
            option, separator, value = word.partition(":")
        if option == short or option.lower() == long:
            method = value if separator else (arguments[index + 1] if index + 1 < len(arguments) else "")
            if method.lower() == "delete":
                return True
        if option.startswith(short) and option[len(short) :].lower() == "delete":
            return True
    return False


def package_decision(tool, args, words):
    operation = words[0] if words else ""
    if tool == "npm" and (
        operation == "publish"
        or operation in {"install", "i", "add", "uninstall", "remove", "rm", "update", "up"}
        and has_option(args, GLOBAL_FLAGS)
    ):
        return "deny", "パッケージ公開やグローバルな npm 環境の変更は禁止されています。"
    if (
        tool in {"brew", "winget"} and operation in {"install", "uninstall", "upgrade"}
        or tool == "cargo" and operation in {"install", "uninstall"}
        or tool == "dotnet" and words[:1] == ["tool"]
        and words[1:2] in (["install"], ["uninstall"], ["update"]) and has_option(args, GLOBAL_FLAGS)
    ):
        return "deny", "マシン全体のパッケージやツールの変更は禁止されています。"

    if tool == "uv" and words[:1] == ["pip"]:
        tool, words = "pip", words[1:]
        operation = words[0] if words else ""
    if re.fullmatch(r"pip(?:3(?:\.\d+)?)?", tool) and operation in {"install", "uninstall", "sync"}:
        if has_option(args, SYSTEM_PYTHON_FLAGS):
            return "deny", "ユーザー全体またはシステムの Python 環境を変更する操作は禁止されています。"
        return "ask", "Python の依存関係を変更するため、実行内容を確認してください。"
    if (
        tool in {"npm", "pnpm", "yarn", "bun"}
        and operation in {"install", "i", "ci", "add", "remove", "uninstall", "update", "upgrade"}
        or tool == "uv" and operation in {"add", "remove", "sync", "lock"}
        or tool == "dotnet" and (operation == "add" or words[:2] == ["tool", "install"])
    ):
        return "ask", "プロジェクトの依存関係を変更するため、実行内容を確認してください。"
    return None


def command_decision(words, depth):
    while words and (ASSIGNMENT.match(words[0]) or words[0].lower() in CONTROL_WORDS):
        words = words[1:]
    if not words:
        return None

    tool, args = executable(words[0]), words[1:]
    if tool in SHELLS | WRAPPERS | DYNAMIC_COMMANDS:
        # Literal wrapped commands can still be denied. Indirection whose
        # contents are unknown always requires approval.
        if depth < 6:
            if tool in SHELLS:
                for index, word in enumerate(args[:-1]):
                    if word.lower() in SHELL_COMMAND_FLAGS:
                        decision = inspect_command(" ".join(args[index + 1 :]), depth + 1)
                        if decision and decision[0] == "deny":
                            return decision
                        break
            else:
                for index, word in enumerate(args):
                    if executable(word) in POLICY_TOOLS | SHELLS | WRAPPERS | DYNAMIC_COMMANDS:
                        decision = command_decision(args[index:], depth + 1)
                    elif any(char.isspace() for char in word):
                        decision = inspect_command(word, depth + 1)
                    else:
                        continue
                    if decision and decision[0] == "deny":
                        return decision
        return "ask", "間接的にコマンドを実行するため、実行内容を確認してください。"

    if tool in {"gws", "mail", "sendmail", "mailx"}:
        return "deny", "Google Workspace やメール送信コマンドの実行は禁止されています。"
    if tool == "git":
        if subcommands(args, GIT_VALUE_OPTIONS)[:1] in (["reset"], ["rebase"], ["clean"]):
            return "deny", "履歴や未追跡ファイルを変更する Git 操作は禁止されています。"
        if any(re.match(r"^(?:-c)?alias\.", arg, re.I) for arg in args):
            return "ask", "Git の別名を指定しているため、実行内容を確認してください。"
    if tool == "gh":
        gh_words = subcommands(args, GH_VALUE_OPTIONS)
        if (
            gh_words[:1] in (["auth"], ["secret"])
            or gh_words[:2] == ["repo", "delete"]
            or gh_words[:1] == ["api"]
            and (
                http_delete(args, "-X", "--method")
                or "graphql" in gh_words and any(re.search(r"\bdelete\w*", arg, re.I) for arg in args)
            )
        ):
            return "deny", "認証・シークレットの操作や GitHub 上の削除は禁止されています。"
    if tool == "curl" and http_delete(args, "-X", "--request"):
        return "deny", "HTTP DELETE リクエストは禁止されています。"
    if tool in {"invoke-webrequest", "invoke-restmethod", "iwr", "irm"} and http_delete(args, "-method", "-method"):
        return "deny", "HTTP DELETE リクエストは禁止されています。"

    positional = subcommands(args, TOOL_VALUE_OPTIONS.get(tool, ()))
    if (
        tool == "terraform" and positional[:1] == ["destroy"]
        or tool == "docker" and positional[:2] == ["system", "prune"]
        or tool in {"aws", "gcloud", "az"}
        and any(re.match(r"^(?:delete|destroy|terminate|stop)(?:-|$)", word) for word in positional)
    ):
        return "deny", "インフラやクラウドリソースを削除する操作は禁止されています。"
    return package_decision(tool, args, positional)


def inspect_command(command, depth=0):
    if PROTECTED_PATH.search(command.replace("\\", "/")):
        return "deny", PROTECTED_PATH_MESSAGE

    pending_ask = None
    words = []
    position = 0
    text = command + "\n"
    for token in TOKEN.finditer(text):
        if text[position : token.start()].strip():
            pending_ask = "構文を確認できないコマンドです。"
        position = token.end()
        if token.group("word") is not None:
            word = token.group().replace('"', "").replace("'", "")
            if PROTECTED_PATH.search(word.replace("\\", "/")):
                return "deny", PROTECTED_PATH_MESSAGE
            if not words and "\\" in word and not re.match(r"^(?:[A-Za-z]:|\.{1,2})?\\", word):
                pending_ask = "パスまたはエスケープを含む実行ファイル名を確認してください。"
            words.append(word)
            continue
        decision = command_decision(words, depth)
        if decision and decision[0] == "deny":
            return decision
        if decision:
            pending_ask = decision[1]
        words = []
    if re.search(r"[\x60^]|\$\(|\$\{|\$[A-Za-z_]|\%[A-Za-z_]\w*%|\\(?:\r?\n|[ \t])", command):
        pending_ask = "変数展開、エスケープ、またはコマンド置換を含むため、実行内容を確認してください。"
    return ("ask", pending_ask) if pending_ask else None


def decide(payload):
    if not isinstance(payload, dict):
        return "deny", "フックへの入力が不正です。"
    command = payload.get("command")
    if not isinstance(command, str) or not command.strip() or "\x00" in command:
        return "deny", "フックへのコマンド入力が不正です。"
    if len(command) > 32_768:
        return "deny", "コマンドが長すぎるため、安全に確認できません。"
    decision = inspect_command(command)
    if decision:
        return decision

    cwd = payload.get("cwd")
    roots = payload.get("workspace_roots")
    if not isinstance(cwd, str) or not isinstance(roots, list) or not roots or not all(isinstance(root, str) for root in roots):
        return "ask", "ワークスペースと作業ディレクトリを確認できません。"
    try:
        directory = Path(cwd).resolve(strict=True)
        ancestors = {directory, *directory.parents}
        inside_workspace = any(Path(root).resolve(strict=True) in ancestors for root in roots)
    except (OSError, ValueError, RuntimeError):
        inside_workspace = False
    if not inside_workspace:
        return "ask", "ワークスペース外で実行するため、確認が必要です。"
    if payload.get("sandbox") is not True and tuple(command.split()) not in SAFE_OUTSIDE_SANDBOX:
        return "ask", "Sandbox 外で実行するため、確認が必要です。"
    return "allow", None


def main():
    try:
        payload = json.load(sys.stdin)
    except (ValueError, UnicodeError):
        payload = None
    permission, message = decide(payload)
    response = {"permission": permission}
    if message:
        response.update(user_message=message, agent_message=message)
    print(json.dumps(response))


if __name__ == "__main__":
    main()
