#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Pre-tool-use hook enforcing PROMPT.md §2 and §8.3.

Reads the hook event JSON on stdin. Exit 0 allows the call; exit 2 rejects it
and the reason on stderr is returned to the agent.

The role of the calling agent comes from the NASHI_ROLE environment variable
or, failing that, from the event's agent_type (subagent definition name).
"""
import json
import os
import re
import shlex
import sys

IMAGE_EXT = r"\.(png|jpe?g|gif|webp|heic|heif|tiff?|bmp|ico|icns|pdf)"
IMAGE_PATH = re.compile(r"(^|/)(conformance|docs)/(?!fixtures/)[^\s'\";|&<>]*" + IMAGE_EXT + r"$", re.I)
FIXTURE_PATH = re.compile(r"(^|/)conformance/fixtures/")
PROMPT_PATH = re.compile(r"(^|/)PROMPT\.md$")
HOLDOUT_PATH = re.compile(r"(^|/)conformance/(holdout|goldens/_holdout)(/|$)")
# Apple SDK / Xcode / simulator-runtime locations and API-description file kinds.
SDK_PATH = re.compile(
    r"(\.sdk(/|\b)|Xcode[^/\s]*\.app|CoreSimulator|\.simruntime|\.platform(/|\b)|"
    r"/Library/Developer|\.swiftinterface\b|\.tbd\b|\.framework(/|\b)|\.swiftmodule\b|xcrun\s+--show-sdk)"
)
EXTRACT_ALWAYS = {"swift-api-digester", "swift-symbolgraph-extract", "class-dump", "class-dump-z", "dsdump", "jtool", "jtool2"}
EXTRACT_ON_SDK = {
    "nm", "otool", "strings", "objdump", "llvm-nm", "llvm-objdump", "llvm-otool", "llvm-strings",
    "dyld_info", "dwarfdump", "llvm-dwarfdump", "readelf", "llvm-readelf", "lipo", "tapi", "xxd", "hexdump",
    "cat", "less", "more", "head", "tail", "grep", "egrep", "fgrep", "rg", "ag", "find", "ls", "cp", "scp",
    "rsync", "tar", "zip", "ditto", "open", "sed", "awk", "bat", "view", "vim", "vi", "nano", "tree", "du", "file",
    "python", "python3", "plutil", "mdfind", "locate",
}
REMOTE_TOOLS = {"ssh", "scp", "rsync", "sftp", "mosh", "autossh", "sshpass"}
WRITE_CMDS = {"tee", "mv", "cp", "rm", "truncate", "dd", "chmod", "chown", "ln", "install", "touch", "unlink", "shred", "patch", "rsync"}
RULES_PROTECTED = re.compile(r"(^|/)(CLAUDE\.md|RULEBOOK\.md)$")
HARNESS_PROTECTED = re.compile(r"(^|/)(\.claude/|harness/)")
PRIVILEGED_ROLES = {"", "supervisor", "rule-amend"}


def protected_for(role):
    """Pattern of paths the role must not modify, or None (PROMPT.md §8.3, §4.4.2)."""
    if role in PRIVILEGED_ROLES:
        return None
    if role.endswith("-critical"):
        return RULES_PROTECTED
    return re.compile(RULES_PROTECTED.pattern + "|" + HARNESS_PROTECTED.pattern)


def is_implementer(role):
    return role.startswith("implementer")
SEPARATORS = {";", "&&", "||", "|", "&", "|&", "(", ")", "{", "}", "\n", "!", "do", "then", "else"}
WRAPPERS = {"sudo", "env", "command", "exec", "nohup", "time", "nice", "ionice", "timeout", "xargs", "stdbuf", "setsid", "builtin", "caffeinate"}


def deny(reason):
    sys.stderr.write("REJECTED by .claude/hooks/pretool.py: " + reason + "\n")
    sys.exit(2)


def role_of(event):
    role = os.environ.get("NASHI_ROLE") or event.get("agent_type") or ""
    role = role.strip().lower()
    if role.startswith("nashi-"):
        role = role[len("nashi-"):]
    return role


def rel(path, event):
    """Path relative to the project root when inside it, else the path itself."""
    if not path:
        return ""
    root = os.environ.get("CLAUDE_PROJECT_DIR") or event.get("cwd") or os.getcwd()
    p = path if os.path.isabs(path) else os.path.join(event.get("cwd") or root, path)
    p = os.path.normpath(p)
    try:
        real_root = os.path.realpath(root)
        real = os.path.realpath(p)
        if real == real_root or real.startswith(real_root + os.sep):
            r = os.path.relpath(real, real_root)
            return re.sub(r"^\.worktrees/[^/]+(/|$)", "", r) or "."
    except OSError:
        pass
    return p


def split_commands(command):
    """Split a shell command line into simple commands (lists of words)."""
    lexer = shlex.shlex(command.replace("\\\n", " "), posix=True, punctuation_chars=";&|()<>\n")
    lexer.whitespace = " \t\r"
    lexer.whitespace_split = True
    lexer.commenters = ""
    try:
        tokens = list(lexer)
    except ValueError:
        tokens = re.split(r"\s+|(?=[;&|()<>])|(?<=[;&|()<>])", command)
    commands, current = [], []
    for tok in tokens:
        if tok in SEPARATORS or (tok and set(tok) <= set(";&|()\n")):
            if current:
                commands.append(current)
            current = []
        else:
            current.append(tok)
    if current:
        commands.append(current)
    expanded = []
    for words in commands:
        expanded.append(words)
        # Commands hidden in `sh -c '...'`, `bash -lc "..."`, `eval '...'`, $(...) and backticks.
        for i, w in enumerate(words):
            base = os.path.basename(w)
            if base in {"sh", "bash", "zsh", "dash", "eval"}:
                for arg in words[i + 1:]:
                    if not arg.startswith("-") and (" " in arg or base == "eval"):
                        expanded.extend(split_commands(arg))
            for inner in re.findall(r"\$\(([^()]*)\)|`([^`]*)`", w):
                expanded.extend(split_commands(inner[0] or inner[1]))
    return expanded


def program(words):
    """(program basename, argument words) after assignments and wrappers."""
    i = 0
    while i < len(words):
        w = words[i]
        if re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", w):
            i += 1
        elif os.path.basename(w) in WRAPPERS:
            i += 1
            while i < len(words) and (words[i].startswith("-") or re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", words[i]) or re.match(r"^\d+[smhd]?$", words[i])):
                i += 1
        else:
            break
    if i >= len(words):
        return "", []
    return os.path.basename(words[i]), words[i + 1:]


def git_subcommand(args):
    """(subcommand, rest) skipping git's global options."""
    i = 0
    while i < len(args):
        a = args[i]
        if a in {"-C", "-c", "--git-dir", "--work-tree", "--namespace", "--exec-path"}:
            i += 2
        elif a.startswith("-"):
            i += 1
        else:
            return a, args[i + 1:]
    return "", []


def check_git(args):
    sub, rest = git_subcommand(args)
    flags = [a for a in rest if a.startswith("-")]
    if sub == "stash":
        deny("git stash is prohibited (PROMPT.md §2.4).")
    if sub == "clean":
        deny("git clean is prohibited (PROMPT.md §2.4).")
    if sub == "push":
        deny("git push is prohibited; the repository is never pushed (PROMPT.md §2.4).")
    if sub == "reset" and any(f in {"--hard", "--merge", "--keep"} for f in flags):
        deny("git reset --hard is prohibited (PROMPT.md §2.4).")
    if sub in {"rebase", "filter-branch", "filter-repo", "replace", "gc", "prune"}:
        deny("git %s rewrites or discards history and is prohibited (PROMPT.md §2.4)." % sub)
    if sub == "reflog" and rest and rest[0] in {"expire", "delete"}:
        deny("git reflog %s discards history and is prohibited (PROMPT.md §2.4)." % rest[0])
    if sub == "commit" and any(f == "--amend" or f.startswith("--fixup") or f.startswith("--squash") for f in flags):
        deny("rewriting commits (--amend/--fixup/--squash) is prohibited (PROMPT.md §2.4). Make a new commit.")
    if sub == "commit" and any(f in {"--all", "--include"} or re.match(r"^-[a-zA-Z]*a[a-zA-Z]*$", f) for f in flags):
        deny("git commit -a is prohibited; commit only your files by explicit path (PROMPT.md §2.4).")
    if sub == "add" and (any(f in {"-A", "--all", "-u", "--update"} for f in flags) or any(a in {".", "./", ":/", "*"} for a in rest)):
        deny("blanket git add is prohibited; add only your files by explicit path (PROMPT.md §2.4).")
    if sub == "branch" and any(f in {"-D", "-f", "--force", "-M"} for f in flags):
        deny("forced branch deletion or move is prohibited (PROMPT.md §2.4).")
    if sub == "update-ref" or (sub == "tag" and any(f in {"-f", "--force"} for f in flags)):
        deny("direct ref rewriting is prohibited (PROMPT.md §2.4).")
    if sub in {"checkout", "switch"} and any(f in {"-f", "--force", "--discard-changes", "-B", "-C"} for f in flags):
        deny("forced checkout discards work and is prohibited (PROMPT.md §2.4).")
    if sub in {"checkout", "restore"} and any(a in {".", "./", ":/"} for a in rest):
        deny("blanket checkout/restore discards others' work and is prohibited (PROMPT.md §2.4).")
    if sub == "remote" and rest and rest[0] in {"add", "set-url"}:
        deny("adding or changing remotes is prohibited; nothing is published (PROMPT.md §2.4).")
    if sub == "worktree" and rest and rest[0] in {"add", "remove", "prune", "move"}:
        deny("worktrees are managed by harness/shards only (PROMPT.md §4.5).")


def writes_file(command, commands, pattern):
    """Heuristic: does the command line modify a path matching `pattern`?"""
    for m in re.finditer(r"(?:>>?|>\|)\s*(['\"]?)([^\s'\";|&<>]+)\1", command):
        if pattern.search(m.group(2)):
            return True
    for words in commands:
        prog, args = program(words)
        targets = [a for a in args if pattern.search(a)]
        if not targets:
            continue
        if prog in WRITE_CMDS:
            return True
        if prog in {"sed", "perl", "ruby"} and any(re.match(r"^-[a-zA-Z]*i", a) or a.startswith("--in-place") for a in args):
            return True
        if prog == "git":
            sub, _ = git_subcommand(args)
            if sub in {"checkout", "restore", "rm", "mv", "apply", "update-index"}:
                return True
        if prog in {"curl", "wget", "convert", "magick", "sips", "nashi", "python", "python3", "node", "swift"}:
            for i, a in enumerate(args):
                if pattern.search(a) and i > 0 and args[i - 1] in {"-o", "-O", "--output", "--out"}:
                    return True
            if prog in {"python", "python3", "node", "perl", "ruby"}:
                return True
        if prog in {"convert", "magick"} and pattern.search(args[-1]):
            return True
    return False


def check_bash(event, role):
    command = (event.get("tool_input") or {}).get("command") or ""
    commands = split_commands(command)
    for words in commands:
        prog, args = program(words)
        if not prog:
            continue
        if prog == "git":
            check_git(args)
        if prog in REMOTE_TOOLS:
            deny("direct %s is prohibited; only the oracle daemon talks to the Mac. Queue work with harness/oracle-request (PROMPT.md §4.5)." % prog)
        if prog in {"swift", "swift-build", "swift-test", "swift-run"}:
            sub = prog[6:] if "-" in prog else next((a for a in args if not a.startswith("-")), "")
            if sub in {"build", "test", "run"}:
                deny("direct swift %s is prohibited; use harness/build-request so the shard's build daemon builds (PROMPT.md §4.5)." % sub)
            if sub in {"symbolgraph-extract", "api-digester"}:
                deny("API extraction tools are prohibited (PROMPT.md §2.1 item 2).")
        if prog in EXTRACT_ALWAYS or "symbolgraph-extract" in words or "swift-api-digester" in " ".join(words):
            deny("API extraction tools are prohibited (PROMPT.md §2.1 item 2).")
        if prog in EXTRACT_ON_SDK and any(SDK_PATH.search(a) for a in args):
            deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
        if prog in {"xcrun", "xcodebuild", "simctl", "xcode-select"} :
            deny("Xcode tools run only on the Mac via the oracle daemon (PROMPT.md §4.5).")
    if writes_file(command, commands, PROMPT_PATH):
        deny("PROMPT.md must not be modified (PROMPT.md §2.4). Write interpretations in PROMPT_AMENDMENTS.md.")
    if writes_file(command, commands, IMAGE_PATH):
        deny("image files must not be written into conformance/ or docs/ (PROMPT.md §7.8). Only conformance/fixtures/ may hold self-made test inputs.")
    if is_implementer(role):
        if re.search(r"holdout", command, re.I):
            deny("implementers must not read or run the holdout (PROMPT.md §7.4).")
        for words in commands:
            prog, args = program(words)
            if prog in {"grep", "egrep", "fgrep", "rg", "ag", "find", "cat", "ls", "tree", "tar", "cp", "git", "head", "tail", "less", "awk", "sed", "xargs", "python3", "python"}:
                for a in args:
                    r = rel(a, event) if not a.startswith("-") else None
                    if r in {".", "conformance", "conformance/goldens"} or a in {"*", "conformance/*", "conformance/goldens/*", "**"}:
                        deny("implementers must scope file commands below conformance/probes, conformance/goldens/<Module>, or Sources/ so the holdout is not read (PROMPT.md §7.4).")
    protected = protected_for(role)
    if protected and writes_file(command, commands, protected):
        deny("this role must not edit CLAUDE.md or RULEBOOK.md, and only critical-path roles edit .claude/ or harness/ (PROMPT.md §8.3).")


def check_write(event, role, path):
    r = rel(path, event)
    if PROMPT_PATH.search(r):
        deny("PROMPT.md must not be modified (PROMPT.md §2.4). Write interpretations in PROMPT_AMENDMENTS.md.")
    if IMAGE_PATH.search(r):
        deny("image files must not be written into conformance/ or docs/ (PROMPT.md §7.8).")
    if os.path.basename(r) == "AGENTS.md":
        deny("AGENTS.md must not be created (PROMPT.md §8.3).")
    protected = protected_for(role)
    if protected and protected.search(r):
        deny("this role must not edit CLAUDE.md or RULEBOOK.md, and only critical-path roles edit .claude/ or harness/ (PROMPT.md §8.3).")
    if is_implementer(role) and HOLDOUT_PATH.search(r):
        deny("implementers must not touch the holdout (PROMPT.md §7.4).")


def check_read(event, role, path, recursive):
    r = rel(path, event) if path else "."
    if SDK_PATH.search(path or ""):
        deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
    if is_implementer(role):
        if HOLDOUT_PATH.search(r) or HOLDOUT_PATH.search(r + "/"):
            deny("implementers must not read conformance/holdout/ or its goldens (PROMPT.md §7.4).")
        if recursive and r in {".", "conformance", "conformance/goldens"}:
            deny("implementers must scope searches below conformance/probes, conformance/goldens/<Module>, or Sources/ so the holdout is not read (PROMPT.md §7.4).")


def main():
    try:
        event = json.load(sys.stdin)
    except ValueError:
        deny("hook input was not valid JSON; failing closed.")
    tool = event.get("tool_name") or ""
    inp = event.get("tool_input") or {}
    role = role_of(event)
    if tool == "Bash":
        check_bash(event, role)
    elif tool in {"Write", "Edit", "MultiEdit"}:
        check_write(event, role, inp.get("file_path") or "")
    elif tool == "NotebookEdit":
        check_write(event, role, inp.get("notebook_path") or "")
    elif tool == "Read":
        check_read(event, role, inp.get("file_path") or "", False)
    elif tool in {"Grep", "Glob"}:
        check_read(event, role, inp.get("path") or "", True)
        pattern = (inp.get("glob") or "") + " " + (inp.get("pattern") or "" if tool == "Glob" else "")
        if is_implementer(role) and re.search(r"holdout", pattern, re.I):
            deny("implementers must not read conformance/holdout/ or its goldens (PROMPT.md §7.4).")
        if SDK_PATH.search(pattern):
            deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
    sys.exit(0)


if __name__ == "__main__":
    main()
