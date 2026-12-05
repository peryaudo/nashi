#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Pre-tool-use hook enforcing PROMPT.md §2 and §8.3.

Reads the hook event JSON on stdin. Exit 0 allows the call; exit 2 rejects it and the reason on
stderr is returned to the agent. Malformed input is rejected.

The hook stops mistakes by cooperating agents; it parses shell text heuristically and is not a
sandbox. The judges (make check, the merge queue, adversarial review) are the second line.
"""
import json
import os
import re
import shlex
import sys

ROOT = os.path.realpath(os.environ.get("CLAUDE_PROJECT_DIR") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))

IMAGE_EXT = r"\.(png|jpe?g|gif|webp|heic|heif|tiff?|bmp|ico|icns)$"
IMAGE_PATH = re.compile(r"(^|/)(conformance/(?!fixtures/)|docs/)(.*/)?[^/]*" + IMAGE_EXT, re.I)
IMAGE_DIR = re.compile(r"(^|/)(conformance(?!/fixtures)|docs)(/|$)")
PROMPT_PATH = re.compile(r"(^|/)PROMPT\.md$")
# What implementers must not read: the holdout, its goldens, the oracle daemon's copies of both
# (below holdout-named directories), and the oracle's queue, whose jobs name holdout probes (RULEBOOK R56).
HOLDOUT_PATH = re.compile(r"(^|/)conformance/(holdout|goldens/_holdout)(/|$)|^oracle/queue(/|$)")
# Directories that are not holdout-named themselves but have a holdout-named directory below them:
# every conformance/ and conformance/goldens/, and what leads to the oracle daemon's copies
# (oracle/results/conformance/holdout, oracle/cache/conformance/holdout, oracle/cache/conformance/goldens/_holdout).
HOLDOUT_PARENT = re.compile(r"^(\.|\.worktrees|oracle|oracle/(results|cache))$|(^|/)conformance(/goldens)?$")
HOLDOUT_WORD = re.compile(r"conformance/holdout|goldens/_holdout|\boracle/queue\b|\bHOLDOUT=|--holdout\b")
SHELL_PATTERN = re.compile(r"[*?\[{]")
# Options of grep, rg, and ag whose value is a file filter or the pattern, not a place to search.
FILTER_OPTIONS = {"-g", "--glob", "--iglob", "--include", "--exclude", "--exclude-dir"}
PATTERN_OPTIONS = {"-e", "--regexp", "-f", "--file"}
GOLDEN_PATH = re.compile(r"(^|/)conformance/(goldens/|PASSING\.txt$|STATUS\.json$|quarantine\.txt$)")
PROBE_PATH = re.compile(r"(^|/)conformance/(probes|holdout|regressions)/")
RULES_PROTECTED = re.compile(r"(^|/)(CLAUDE\.md|RULEBOOK\.md|PROMPT_AMENDMENTS\.md)$")
HARNESS_PROTECTED = re.compile(r"(^|/)(\.claude/|harness/(?!state/)|tools/|Makefile$|Package\.swift$)")
# Locations of Apple's SDK, Xcode, and simulator runtimes, and API-description files inside them.
APPLE_PLACE = r"(\.sdk(/|$)|Xcode[^/\s]*\.app|CoreSimulator|\.simruntime|iPhone(OS|Simulator)\.platform|/Library/Developer|/Applications/Xcode)"
SDK_PATH = re.compile(APPLE_PLACE + r"|xcrun\s+--show-sdk|[A-Za-z]+\.framework/\S|(^|/)(UIKit|SwiftUI|Foundation|CoreGraphics|QuartzCore|CoreText|Combine)[^/]*\.(swiftinterface|tbd)$")
# Network sources that would deliver SDK contents or a third-party reimplementation (§2.1.2, §2.2.1).
FORBIDDEN_SOURCE = re.compile(
    r"(\.sdk(/|\b)|\.tbd\b|\.swiftinterface\b|/Headers/\w+\.h\b|theos/sdks|xcode-?sdk|sdks?/iPhone|iPhoneOS\d|"
    r"gnustep|openswiftui|tokamak|darling|winobjc|cocotron|apportable|libs-base|libs-gui|libs-corebase|uikit-cross-platform|OpenCombine)", re.I)

SHELLS = {"sh", "bash", "zsh", "dash", "ksh", "eval", "source", "."}
SEPARATORS = {";", "&&", "||", "|", "&", "|&", "(", ")", "\n"}
# Reserved words: bash reads them as such only where a command begins, elsewhere they are words.
RESERVED = {"{", "}", "!", "do", "then", "else", "elif", "if", "while", "until", "fi", "done", "time"}
WRAPPERS = {"sudo", "env", "command", "exec", "nohup", "nice", "ionice", "timeout", "xargs", "stdbuf", "setsid", "builtin", "caffeinate", "limited", "watch", "chronic", "unbuffer"}
# Programs whose arguments are text or lookups, not commands to run.
INERT = {"echo", "printf", "which", "type", "man", "grep", "egrep", "fgrep", "rg", "ag", "apt", "apt-get", "apt-cache", "dpkg", "cat", "ls", "sed", "awk",
         "head", "tail", "wc", "test", "[", "basename", "dirname", "export", "hook-test", "pgrep", "pkill", "killall", "ps"}
REMOTE_TOOLS = {"ssh", "scp", "rsync", "sftp", "mosh", "autossh", "sshpass", "ssh-copy-id"}
XCODE_TOOLS = {"xcrun", "xcodebuild", "simctl", "xcode-select"}
EXTRACT_ALWAYS = {"swift-api-digester", "swift-symbolgraph-extract", "class-dump", "class-dump-z", "dsdump", "jtool", "jtool2", "symbolgraph-extract"}
PUBLISHERS = {"gh", "hub", "glab", "twine"}
PUBLISH_VERBS = {"npm": {"publish"}, "yarn": {"publish"}, "pnpm": {"publish"}, "cargo": {"publish"}, "gem": {"push"}, "pod": {"trunk"}, "docker": {"push"}}
NETWORK = {"curl", "wget", "git", "pip", "pip3", "npm", "aria2c", "http", "https", "lynx", "w3m", "svn", "hg"}
DELETE_CMDS = {"rm", "unlink", "shred"}
MODIFY_ALL_ARGS = {"tee", "truncate", "touch", "chmod", "chown", "mv", "patch"} | DELETE_CMDS
MODIFY_LAST_ARG = {"cp", "install", "ln", "rsync"}
IMAGE_READERS = {"ls", "file", "stat", "cat", "du", "test", "[", "echo", "git", "head", "wc", "sha256sum", "find", "identify", "xxd", "cmp", "diff", "printf"} | DELETE_CMDS
SEARCHERS = {"grep", "egrep", "fgrep", "rg", "ag", "find", "ls", "tree", "tar", "cp", "cat", "head", "tail", "less", "more", "awk", "sed", "wc", "du", "zip", "bat", "xxd"}
PRIVILEGED_ROLES = {"", "supervisor", "rule-amend"}
# The planner (PROMPT_AMENDMENTS item 35 (a)) writes these two files in the root worktree and nothing
# else anywhere. In Bash it runs only the programs below, which write no file but where a redirect or
# tee points, and of git only what reads.
PLANNER = "planner"
PLANNER_WRITES = {"BACKLOG.md", "DECISIONS.md"}
PLANNER_DISCARD = {"/dev/null"}
PLANNER_GIT = {"", "status", "log", "show", "diff", "grep", "blame", "ls-files", "ls-tree", "rev-parse", "rev-list",
               "cat-file", "describe", "shortlog", "merge-base", "for-each-ref", "name-rev", "whatchanged", "version", "help"}
PLANNER_PROGRAMS = {"cat", "ls", "head", "tail", "wc", "grep", "egrep", "fgrep", "rg", "echo", "printf", "true", "false",
                    "test", "[", "basename", "dirname", "pwd", "stat", "du", "cut", "tr", "nl", "diff", "cmp", "comm",
                    "jq", "realpath", "readlink", "sha256sum", "tee", "find", "sed", "git", "next-work"}
PLANNER_GIT_OPTIONS = {"-C", "--no-pager", "-P", "--no-optional-locks", "--literal-pathspecs", "--no-replace-objects"}
# find actions that run a program or write a file; git options that write a file or run a program.
PLANNER_FIND_ACTIONS = {"-exec", "-execdir", "-ok", "-okdir", "-delete", "-fprint", "-fprint0", "-fprintf", "-fls"}
PLANNER_SED_SCRIPT = re.compile(r"^(\d+|\$)(,(\d+|\$))?p$")
PLANNER_MESSAGE = "the planner writes only BACKLOG.md and DECISIONS.md, and nothing else anywhere (PROMPT_AMENDMENTS item 35 (a))."
PLANNER_RUN_MESSAGE = ("the planner writes only BACKLOG.md and DECISIONS.md, and nothing else anywhere: in Bash it runs only programs "
                       "that read (%s), writes only by a redirect or tee into those two files, and does not commit, merge, build, "
                       "launch, or run the harness (PROMPT_AMENDMENTS item 35 (a)).")


def deny(reason):
    sys.stderr.write("REJECTED by .claude/hooks/pretool.py: " + reason + "\n")
    sys.exit(2)


def role_of(event):
    """Role of the caller. A subagent's role is its agent type, whatever the environment says:
    subagents inherit the supervisor session's environment. Only a main session (no agent type)
    takes its role from NASHI_ROLE, and a main session without one is the human-started supervisor."""
    role = (event.get("agent_type") or os.environ.get("NASHI_ROLE") or "").strip().lower()
    return role[len("nashi-"):] if role.startswith("nashi-") else role


def is_implementer(role):
    return role.startswith("implementer")


def changes_no_probes(role):
    return is_implementer(role) or role.startswith("fixer")


def protected_for(role):
    """Pattern of paths the role must not modify, or None (PROMPT.md §8.3, §4.4.2)."""
    if role in PRIVILEGED_ROLES:
        return None
    if role.endswith("-critical"):
        return RULES_PROTECTED
    return re.compile(RULES_PROTECTED.pattern + "|" + HARNESS_PROTECTED.pattern)


def rel(path, base):
    """Path relative to the worktree root it lies in ("." for a root); other paths stay absolute."""
    p = os.path.normpath(path if os.path.isabs(path) else os.path.join(base, path))
    try:
        real = os.path.realpath(p)
    except OSError:
        real = p
    if real == ROOT or real.startswith(ROOT + os.sep):
        r = os.path.relpath(real, ROOT)
        return re.sub(r"^\.worktrees/[^/]+(/|$)", "", r) or "."
    return real


def in_root_worktree(directory):
    real = os.path.realpath(directory)
    return (real == ROOT or real.startswith(ROOT + os.sep)) and not (os.path.relpath(real, ROOT) + os.sep).startswith(".worktrees" + os.sep)


def exposes_holdout(r):
    """True if reading or searching r (as returned by rel) could reach the holdout."""
    if os.path.isabs(r):
        return ROOT == r or ROOT.startswith(r.rstrip("/") + "/")
    return bool(HOLDOUT_PARENT.search(r) or HOLDOUT_PATH.search(r + "/"))


def pattern_root(word):
    """Directory in which the shell expands the wildcards and braces of word: what stands before
    the first of them, less a partial last component. "" is the current directory; None means
    the word has no wildcard or brace."""
    m = SHELL_PATTERN.search(word)
    return os.path.dirname(word[:m.start()]) if m else None


def pattern_reaches_holdout(word, cwd):
    """True if word, expanded by the shell in cwd, could name something that exposes the holdout:
    it expands in a directory that does, or climbs out of where it expands with `..`."""
    root = pattern_root(word)
    if root is None:
        return False
    if re.search(r"(^|/)\.\.(/|$)", word[len(root):]):
        return True
    directory = os.path.join(cwd, os.path.expanduser(root)) if root else cwd
    return exposes_holdout(rel(directory, cwd))


# ---------------------------------------------------------------- shell parsing

def strip_heredocs(command):
    """Remove here-document bodies unless they are fed to a shell, where they are commands. The body
    of an unquoted delimiter keeps its substitutions, which bash runs, as commands of their own."""
    out, lines, i = [], command.split("\n"), 0
    while i < len(lines):
        line = lines[i]
        out.append(line)
        i += 1
        m = re.search(r"(?<!<)<<(?!<)-?\s*([^\s;&|()<>]+)", line)
        if not m:
            continue
        delimiter = re.sub(r"[\\'\"]", "", m.group(1))
        quoted = delimiter != m.group(1)
        feeder = re.split(r"[;&|]+", line[:m.start()])[-1].split()
        to_shell = any(os.path.basename(w) in SHELLS or os.path.basename(w) in REMOTE_TOOLS for w in feeder)
        body = []
        while i < len(lines) and lines[i].strip() != delimiter:
            body.append(lines[i])
            i += 1
        i += 1
        if to_shell:
            out += body
        elif not quoted:
            out += substitutions("\n".join(body), quotes=False)
    return "\n".join(out)


def closing(text, i):
    """Index of the parenthesis that closes the one opened just before text[i] (len(text) if none)."""
    depth = 1
    while i < len(text):
        c = text[i]
        if c == "\\":
            i += 2
            continue
        if c in "'\"":
            j = text.find(c, i + 1)
            i = len(text) if j < 0 else j + 1
            continue
        depth += {"(": 1, ")": -1}.get(c, 0)
        if depth == 0:
            return i
        i += 1
    return len(text)


def substitutions(text, quotes=True):
    """Texts that bash runs as commands inside text: $(...), backticks, and outside double quotes
    the process substitutions <(...) and >(...); nothing inside single quotes, unless quotes is
    False (a here-document body, where quotes are ordinary characters)."""
    out, i, quoted = [], 0, False
    while i < len(text):
        c = text[i]
        if c == "\\":
            i += 2
        elif c == "'" and quotes and not quoted:
            j = text.find("'", i + 1)
            i = len(text) if j < 0 else j + 1
        elif c == '"' and quotes:
            quoted = not quoted
            i += 1
        elif c == "`":
            j = i + 1
            while j < len(text) and text[j] != "`":
                j += 2 if text[j] == "\\" else 1
            out.append(text[i + 1:j])
            i = j + 1
        elif text.startswith("$(", i) or (not quoted and c in "<>" and text.startswith("(", i + 1)):
            j = closing(text, i + 2)
            out.append(text[i + 2:j])
            i = j + 1
        else:
            i += 1
    return out


def join_lines(text):
    """Text with each backslash-newline deleted, as bash deletes it, joining the pieces into one word."""
    return re.sub(r"(?<!\\)((?:\\\\)*)\\\n", r"\1", text)


def lex(text):
    """Tokens of a shell line with quotes kept; None if the quoting is unbalanced."""
    lexer = shlex.shlex(text, posix=False, punctuation_chars=";&|()<>\n")
    lexer.whitespace = " \t\r"
    lexer.whitespace_split = True
    lexer.commenters = ""
    try:
        return list(lexer)
    except ValueError:
        return None


def simple_commands(command, depth=0):
    """Split shell text into simple commands: lists of unquoted words. Nested shells
    (sh -c, eval, $(...), backticks, <(...)) are expanded into further commands."""
    command = join_lines(command)
    tokens = lex(command)
    if tokens is None:
        tokens = []
        for line in command.split("\n"):
            line_tokens = lex(line)
            if line_tokens is None:
                line_tokens = [t for t in re.split(r"\s+|(?=[;&|()<>])|(?<=[;&|()<>])", line.replace("'", " ").replace('"', " ")) if t]
            tokens += line_tokens + ["\n"]
    commands, current, nested = [], [], substitutions(command) if depth < 4 else []
    for tok in tokens:
        if tok in SEPARATORS or (tok in RESERVED and not current) or (tok and set(tok) <= set(";&|()\n")):
            if current:
                commands.append(current)
            current = []
            continue
        literal = len(tok) >= 2 and tok[0] == "'" and tok[-1] == "'"
        word = tok[1:-1] if literal or (len(tok) >= 2 and tok[0] == '"' and tok[-1] == '"') else re.sub(r"(?<!\\)['\"]", "", tok)
        if not literal and depth < 4:
            for inner in re.findall(r"\$\(((?:[^()]|\([^()]*\))*)\)|`([^`]*)`", word):
                nested.append(inner[0] or inner[1])
        current.append(word)
    if current:
        commands.append(current)
    result = []
    for words in commands:
        result.append(words)
        for i, w in enumerate(words):
            if os.path.basename(w) in SHELLS - {"source", "."} and depth < 4:
                for arg in words[i + 1:]:
                    if not arg.startswith("-") and (" " in arg or ";" in arg or os.path.basename(w) == "eval"):
                        result.extend(simple_commands(arg, depth + 1))
    for inner in nested:
        result.extend(simple_commands(inner, depth + 1))
    return result


def program(words):
    """(index of the program word, its basename) after assignments, redirections, and wrappers."""
    i = 0
    while i < len(words):
        w = words[i]
        base = os.path.basename(w)
        if re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", w):
            i += 1
        elif re.match(r"^\d*[<>]+&?\d*$", w):
            i += 1 if re.search(r"&\d$", w) else 2
        elif re.match(r"^\d+$", w) and i + 1 < len(words) and re.match(r"^[<>]", words[i + 1]):
            i += 1
        elif base == "command" and i + 1 < len(words) and words[i + 1] in {"-v", "-V"}:
            return i, base
        elif base in WRAPPERS:
            i += 1
            # wrapper options and their values: flags, VAR=x, durations, signal names, user names
            while i < len(words) and (words[i].startswith("-") or re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", words[i])
                                      or re.match(r"^\d+(\.\d+)?[smhd]?$", words[i]) or words[i - 1] in {"-s", "-u", "-g", "-k", "-n", "-c", "--signal", "--user"}):
                i += 1
        else:
            return i, base
    return len(words), ""


def long_opt(flag, name):
    """True if flag is name or an abbreviation git would accept for it."""
    flag = flag.split("=")[0]
    return flag.startswith("--") and len(flag) >= 4 and name.startswith(flag)


def git_subcommand(args):
    i = 0
    while i < len(args):
        a = args[i]
        if a in {"-C", "-c", "--git-dir", "--work-tree", "--namespace", "--exec-path", "--attr-source", "--config-env", "--super-prefix", "--list-cmds"}:
            i += 2
        elif a.startswith("-"):
            i += 1
        else:
            return a, args[i + 1:]
    return "", []


def check_git(args, role, cwd):
    directory = cwd
    for i, a in enumerate(args[:-1]):
        if a == "-C":
            directory = os.path.join(directory, args[i + 1])
        if a == "-c" and re.match(r"(?i)alias\.", args[i + 1]):
            deny("git aliases defined on the command line are prohibited (PROMPT.md §2.4).")
    sub, rest = git_subcommand(args)
    flags = [a for a in rest if a.startswith("-")]
    before_dashes = rest[:rest.index("--")] if "--" in rest else rest
    worker = role not in PRIVILEGED_ROLES

    def has(name):
        return any(long_opt(f, name) for f in flags)

    if role == PLANNER and sub not in PLANNER_GIT:
        deny("the planner runs only git commands that read; git %s changes the repository, and the supervisor commits what the planner wrote (PROMPT_AMENDMENTS item 35 (a))." % sub)
    global_options = args[:len(args) - len(rest) - (1 if sub else 0)]
    if role == PLANNER and (any(a in {"-c", "--config-env"} or a.startswith("--config-env=") or a.startswith("--exec-path") for a in global_options)
                            or has("--output") or has("--open-files-in-pager") or any(re.match(r"^-[a-zA-Z]*O", f) for f in flags if sub == "grep")
                            or (sub == "help" and any(f in {"-w", "-m", "-i"} or long_opt(f, "--web") or long_opt(f, "--man") or long_opt(f, "--info") for f in flags))):
        deny("the planner runs only git commands that read; --output, -O, -c, --exec-path, and help -w/-m/-i write files or run programs (PROMPT_AMENDMENTS item 35 (a)).")
    # Of the options before the subcommand only these, so that none takes the subcommand as its value.
    options = iter(global_options)
    for a in options:
        if role == PLANNER and a not in PLANNER_GIT_OPTIONS:
            deny("the planner runs only git commands that read; before the subcommand it gives only -C <dir>, %s (PROMPT_AMENDMENTS item 35 (a))."
                 % ", ".join(sorted(PLANNER_GIT_OPTIONS - {"-C"})))
        if a == "-C":
            next(options, None)

    if sub == "stash":
        deny("git stash is prohibited (PROMPT.md §2.4).")
    if sub == "clean":
        deny("git clean is prohibited (PROMPT.md §2.4).")
    if sub in {"push", "send-email", "request-pull", "bundle", "svn"}:
        deny("git %s is prohibited; nothing leaves this repository (PROMPT.md §2.4)." % sub)
    if sub == "reset":
        positional = [a for a in before_dashes if not a.startswith("-")]
        moves = positional and "--" not in rest and any(re.search(r"HEAD|[~^@]|^[0-9a-f]{7,40}$", a) for a in positional)
        if any(has(n) for n in ("--hard", "--soft", "--mixed", "--merge", "--keep")) or moves:
            deny("git reset --hard, and any reset that moves the branch, is prohibited; only `git reset -- <paths>` to unstage is allowed (PROMPT.md §2.4).")
    if sub in {"rebase", "filter-branch", "filter-repo", "replace", "gc", "prune"}:
        deny("git %s rewrites or discards history and is prohibited (PROMPT.md §2.4)." % sub)
    if sub == "pull" and (has("--rebase") or "-r" in flags or worker):
        deny("git pull is prohibited here; there is no upstream, and rebasing rewrites history (PROMPT.md §2.4).")
    if sub == "reflog" and rest and rest[0] in {"expire", "delete"}:
        deny("git reflog %s discards history and is prohibited (PROMPT.md §2.4)." % rest[0])
    if sub == "commit":
        if has("--amend") or has("--fixup") or has("--squash"):
            deny("rewriting commits (--amend/--fixup/--squash) is prohibited (PROMPT.md §2.4). Make a new commit.")
        if has("--all") or has("--include") or any(re.match(r"^-[a-zA-Z]*a[a-zA-Z]*$", f) for f in flags):
            deny("git commit -a is prohibited; commit only your files by explicit path (PROMPT.md §2.4).")
    if sub == "add" and (has("--all") or has("--update") or any(f in {"-A", "-u"} for f in flags) or any(a in {".", "./", ":/", "*", "**"} for a in rest)):
        deny("blanket git add is prohibited; add only your files by explicit path (PROMPT.md §2.4).")
    if sub == "branch" and (has("--force") or any(re.match(r"^-[a-zA-Z]*[DfM]", f) for f in flags)):
        deny("forced branch deletion or move is prohibited (PROMPT.md §2.4).")
    if sub == "update-ref" or (sub == "tag" and (has("--force") or "-f" in flags)):
        deny("direct ref rewriting is prohibited (PROMPT.md §2.4).")
    if sub in {"checkout", "switch"} and (has("--force") or has("--discard-changes") or any(re.match(r"^-[a-zA-Z]*[fBC]", f) for f in flags)):
        deny("forced checkout discards work and is prohibited (PROMPT.md §2.4).")
    if sub in {"checkout", "restore"} and any(a in {".", "./", ":/", "*", "**", ":/*"} for a in rest):
        deny("blanket checkout/restore discards others' work and is prohibited (PROMPT.md §2.4).")
    if sub == "remote" and rest and rest[0] in {"add", "set-url", "rename"}:
        deny("adding or changing remotes is prohibited; nothing is published (PROMPT.md §2.4).")
    if sub == "worktree" and rest and rest[0] in {"add", "remove", "prune", "move"}:
        deny("worktrees are managed by harness/shards only (PROMPT.md §4.5).")
    if sub in {"clone", "fetch", "submodule", "ls-remote"} and any(FORBIDDEN_SOURCE.search(a) for a in rest):
        deny("that repository is an SDK copy or a third-party reimplementation of Apple frameworks (PROMPT.md §2.1 item 2, §2.2 item 1).")
    if worker:
        if sub in {"merge", "cherry-pick", "am"} and not has("--abort"):
            deny("workers do not merge; changes reach main only through harness/merge-request (PROMPT.md §4.5).")
        if sub in {"commit", "add", "rm", "mv", "revert"} and in_root_worktree(directory):
            deny("workers commit only inside their shard worktree, never in the root worktree (PROMPT.md §4.5).")
    if is_implementer(role):
        patch_view = sub in {"show", "diff", "grep"} or (sub == "log" and any(f in {"-p", "-u"} or long_opt(f, "--patch") or f.startswith("-S") or f.startswith("-G") for f in flags))
        if patch_view:
            pathspecs = rest[rest.index("--") + 1:] if "--" in rest else []
            if not pathspecs or any(exposes_holdout(rel(p, directory)) or re.search(r"[*?\[]", p) for p in pathspecs):
                deny("implementers must give git %s explicit pathspecs after `--` (for example `-- Sources/`) so that holdout probes are not shown (PROMPT.md §7.4)." % sub)


def redirection(word):
    """True if word is a redirection operator."""
    return bool(re.match(r"^\d*(&?[<>]+[&|]?\d*-?|<>)$", word))


def paths_written(words, start, cwd, deleting_counts):
    """Paths that the simple command modifies, by a conservative reading of its arguments."""
    prog = os.path.basename(words[start]) if start < len(words) else ""
    args = words[start + 1:]
    out = []
    for i, w in enumerate(words[:-1]):
        if re.match(r"^\d*&?>{1,2}\|?$", w) or w in {"&>", "&>>"} or re.match(r"^\d*<>$", w):
            out.append(words[i + 1])
        elif re.match(r"^\d*>&$", w) and not re.match(r"^(\d+-?|-)$", words[i + 1]):
            out.append(words[i + 1])  # `>& file` sends both streams to the file; `>&2` and `>&-` name descriptors
    positional = [a for a in args if not a.startswith("-") and not re.match(r"^\d*&?[<>]", a)]
    if prog in MODIFY_ALL_ARGS and (deleting_counts or prog not in DELETE_CMDS):
        out += positional
    if prog in MODIFY_LAST_ARG and positional:
        out.append(positional[-1])
        if positional[-1].endswith("/") or os.path.isdir(os.path.join(cwd, positional[-1])):
            out += [os.path.join(positional[-1], os.path.basename(src)) for src in positional[:-1]]
    if prog == "dd":
        out += [a[3:] for a in args if a.startswith("of=")]
    if prog in {"sed", "perl", "ruby"} and any(re.match(r"^-[a-zA-Z]*i", a) or a.startswith("--in-place") for a in args):
        out += positional
    if prog == "git":
        sub, rest = git_subcommand(args)
        if sub in {"checkout", "restore", "rm", "mv", "update-index"} and (deleting_counts or sub != "rm"):
            out += [a for a in rest if not a.startswith("-")]
    for i, a in enumerate(args[:-1]):
        if a in {"-o", "-O", "--output", "--out", "--output-document"}:
            out.append(args[i + 1])
    out += [a.split("=", 1)[1] for a in args if re.match(r"^--(output|out|output-document)=.", a)]
    if prog in {"python", "python3", "node", "perl", "ruby"}:
        for i, a in enumerate(args[:-1]):
            if a in {"-c", "-e"} and re.search(r"open\(|write|unlink|remove|rename|truncate|copy|move", args[i + 1]):
                out += re.findall(r"[\w./-]+", args[i + 1])
    return [os.path.join(cwd, p) for p in out]


def planner_may_write(path):
    """True if the planner may write path (absolute): one of its two files in the root worktree."""
    return rel(path, ROOT) in PLANNER_WRITES and in_root_worktree(os.path.dirname(os.path.normpath(path)))


def check_planner_program(words, start, prog, args, cwd):
    """The planner's Bash is an allowlist: a program outside PLANNER_PROGRAMS, or one used in a way
    that writes a file or runs another program, is denied."""
    message = PLANNER_RUN_MESSAGE % ", ".join(sorted(PLANNER_PROGRAMS))
    # No assignment and no wrapper: xargs adds arguments the hook never sees, env --chdir moves the
    # program to another directory.
    if prog not in PLANNER_PROGRAMS or any(re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", w) or os.path.basename(w) in WRAPPERS for w in words[:start]):
        deny(message)
    if prog == "next-work":
        if rel(os.path.join(cwd, words[start]), cwd) != "tools/next-work" or any(a.startswith("--r") or a.startswith("--y") for a in args):
            deny(message)
    elif "/" in words[start]:
        deny(message)
    if prog == "find" and any(a in PLANNER_FIND_ACTIONS for a in args):
        deny(message)
    if prog == "rg" and any(a.startswith("--pre") or a.startswith("--search-zip") or a.startswith("--hostname-bin") or re.match(r"^-[a-zA-Z]*z", a) for a in args):
        deny(message)
    if prog == "sed":
        options = [a for a in args if a.startswith("-")]
        scripts = [a for a in args if not a.startswith("-")][:1]
        if any(o != "-n" for o in options) or not scripts or not PLANNER_SED_SCRIPT.match(scripts[0]):
            deny(message)


def check_bash_writes(words, start, cwd, role, write_rules):
    if role == PLANNER:
        for path in paths_written(words, start, cwd, True):
            if rel(path, cwd) not in PLANNER_DISCARD and not planner_may_write(path):
                deny(PLANNER_MESSAGE)
    for deleting_counts, pattern, message in write_rules:
        if pattern is None:
            continue
        for path in paths_written(words, start, cwd, deleting_counts):
            r = rel(path, cwd)
            if not os.path.isabs(r) and pattern.search(r):
                deny(message)


def check_bash(event, role):
    raw = (event.get("tool_input") or {}).get("command") or ""
    commands = simple_commands(strip_heredocs(raw))
    cwd = event.get("cwd") or ROOT
    image_message = "image files must not be written into conformance/ or docs/ (PROMPT.md §7.8). Only conformance/fixtures/ may hold self-made test inputs."
    write_rules = [
        (True, PROMPT_PATH, "PROMPT.md must not be modified (PROMPT.md §2.4). Write interpretations in PROMPT_AMENDMENTS.md."),
        (False, IMAGE_PATH, image_message),
        (False, GOLDEN_PATH, "goldens and judge outputs are written only by the oracle daemon and the comparator, never by hand (PROMPT.md §2.3 item 3)."),
        (True, PROBE_PATH if changes_no_probes(role) else None, "implementers and fixers must not change probes; fix the implementation (PROMPT.md §2.3 item 3)."),
        (True, protected_for(role), "only the supervisor and rule-amend edit CLAUDE.md, RULEBOOK.md, and PROMPT_AMENDMENTS.md, and only critical-path roles edit .claude/, harness/, tools/, Makefile, or Package.swift (PROMPT.md §8.3, §4.4.2)."),
    ]
    for words in commands:
        start, prog = program(words)
        if not prog:
            # Only assignments and redirections: `> file` still truncates the file.
            if role == PLANNER and any(re.match(r"^[A-Za-z_][A-Za-z0-9_]*=", w) for w in words):
                deny(PLANNER_RUN_MESSAGE % ", ".join(sorted(PLANNER_PROGRAMS)))
            check_bash_writes(words, len(words), cwd, role, write_rules)
            continue
        args = words[start + 1:]
        if prog == "cd":
            # Bash opens the redirections of cd before it changes directory; its target is no redirection.
            check_bash_writes(words, len(words), cwd, role, write_rules)
            targets = [a for i, a in enumerate(args) if not redirection(a) and not (i and redirection(args[i - 1]) and not re.search(r"&\d$", args[i - 1]))]
            targets = [a for a in targets if a not in {"-L", "-P", "-e", "-@", "--"}]
            if role == PLANNER and (len(targets) > 1 or any(a == "-" or "$" in a or "`" in a for a in targets)):
                deny("the planner writes only BACKLOG.md and DECISIONS.md, so it gives cd one written-out directory and the hook knows where those are (PROMPT_AMENDMENTS item 35 (a)).")
            cwd = os.path.normpath(os.path.join(cwd, os.path.expanduser(targets[-1] if targets else "~")))
            if is_implementer(role) and HOLDOUT_PATH.search(rel(cwd, cwd) + "/"):
                deny("implementers must not enter the holdout (PROMPT.md §7.4).")
            continue
        if words[start].startswith("$") or words[start].startswith("`"):
            deny("the program of a command must be written out, not taken from a variable or substitution, so that it can be checked.")

        # -- prohibited programs, wherever they stand in the command (after find -exec, wrappers, ...)
        if prog == "git":
            check_git(args, role, cwd)
        scan = [] if prog == "git" or prog in INERT or (prog == "command" and "-v" in words) else range(start, len(words))
        for i in scan:
            base = os.path.basename(words[i])
            later = words[i + 1:]
            if base in REMOTE_TOOLS:
                deny("direct %s is prohibited; only the oracle daemon talks to the Mac. Queue work with harness/oracle-request (PROMPT.md §4.5)." % base)
            if base in XCODE_TOOLS:
                deny("Xcode tools run only on the Mac via the oracle daemon (PROMPT.md §4.5).")
            if base == "git" and i > start:
                check_git(later, role, cwd)
            if base in {"swift", "swift-build", "swift-test", "swift-run", "swift-package"}:
                verbs = {base[6:]} if "-" in base else {w for w in later if not w.startswith("-")}
                if verbs & {"build", "test", "run"}:
                    deny("direct swift build/test/run is prohibited; use harness/build-request so the shard's build daemon builds (PROMPT.md §4.5).")
                if verbs & {"symbolgraph-extract", "api-digester"}:
                    deny("API extraction tools are prohibited (PROMPT.md §2.1 item 2).")
                if "publish" in verbs:
                    deny("publishing packages is prohibited (PROMPT.md §2.4).")
            if base in EXTRACT_ALWAYS:
                deny("API extraction tools are prohibited (PROMPT.md §2.1 item 2).")
            if base in PUBLISHERS or (base in PUBLISH_VERBS and PUBLISH_VERBS[base] & set(later)):
                deny("publishing, pull requests, and issues are prohibited (PROMPT.md §2.4).")
        if prog not in INERT - {"cat", "ls", "grep", "egrep", "fgrep", "rg", "ag", "sed", "awk", "head", "tail", "wc"} and any(re.search(APPLE_PLACE, a) for a in args):
            deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
        if prog not in {"echo", "printf", "git"}:
            paths = args[1:] if prog in {"grep", "egrep", "fgrep", "rg", "ag", "sed", "awk"} else args
            if any(SDK_PATH.search(a) for a in paths if not a.startswith("-")):
                deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
        if prog in NETWORK and any(FORBIDDEN_SOURCE.search(a) for a in args):
            deny("that source is an SDK copy or a third-party reimplementation of Apple frameworks (PROMPT.md §2.1 item 2, §2.2 item 1).")
        if prog in {"curl", "wget", "http", "https"}:
            for i, a in enumerate(args):
                method = args[i + 1].upper() if a in {"-X", "--request", "--method"} and i + 1 < len(args) else ""
                if method in {"POST", "PUT", "PATCH", "DELETE"} or re.match(r"^(-d|-F|-T|--data|--form|--upload-file|--post-data|--post-file|--body-data)", a) or re.match(r"^-X(POST|PUT|PATCH|DELETE)$", a):
                    deny("sending data to external services is prohibited (PROMPT.md §2.4).")

        if role == PLANNER:
            check_planner_program(words, start, prog, args, cwd)

        # -- writes
        check_bash_writes(words, start, cwd, role, write_rules)
        positional = [a for a in args if not a.startswith("-")]
        if prog not in IMAGE_READERS and any(IMAGE_PATH.search(rel(os.path.join(cwd, a), cwd)) for a in positional):
            deny(image_message)
        if prog in {"cp", "mv", "install", "rsync"} and len(positional) >= 2:
            destination = rel(os.path.join(cwd, positional[-1]), cwd)
            if IMAGE_DIR.search(destination + "/") and any(re.search(IMAGE_EXT, s, re.I) for s in positional[:-1]):
                deny(image_message)

        # -- the holdout
        if is_implementer(role):
            message_next = False
            for a in args:
                if message_next or a.startswith("!"):
                    message_next = False
                    continue
                message_next = prog == "git" and a in {"-m", "--message", "-F"}
                if HOLDOUT_WORD.search(a) or (prog not in {"echo", "printf", "git"} and re.search(r"conformance/[^/\s]*[*?\[{]", a)):
                    deny("implementers must not read or run the holdout (PROMPT.md §7.4).")
                # The words of a search program are read below, where its pattern and filters are told from its places.
                if prog not in SEARCHERS | {"echo", "printf", "git"} and pattern_root(a) and pattern_reaches_holdout(a, cwd):
                    deny("implementers must not read or run the holdout (PROMPT.md §7.4): the wildcard or brace in `%s` is expanded in a directory that leads to it." % a)
            if prog in SEARCHERS:
                recursive = prog in {"rg", "ag", "find", "tree", "tar", "zip", "du"} or any(re.match(r"^-[a-zA-Z]*[rR]", a) or a == "--recursive" for a in args)
                targets = positional[1:] if prog in {"rg", "ag", "grep", "egrep", "fgrep", "awk", "sed"} else positional
                if prog == "find":
                    targets = args[:next((i for i, a in enumerate(args) if a.startswith("-") or a in {"(", "!"}), len(args))]
                if prog in {"rg", "ag", "grep", "egrep", "fgrep"}:
                    # Read again without the values of options: a filter is no place to search, and
                    # a pattern given by an option leaves every positional argument a place.
                    valued = {i + 1 for i, a in enumerate(args) if a in FILTER_OPTIONS | PATTERN_OPTIONS}
                    places = [a for i, a in enumerate(args) if i not in valued and not a.startswith("-")]
                    if not any(a in PATTERN_OPTIONS for a in args):
                        places = places[1:]
                    targets = targets + [a for a in places if a not in targets] + ([] if places or not recursive else ["."])
                    unexpanded = places
                else:
                    unexpanded = targets
                for a in targets or (["."] if recursive else []):
                    if a in {"*", "**"} or (a in unexpanded and pattern_reaches_holdout(a, cwd)) or exposes_holdout(rel(os.path.join(cwd, a), cwd)):
                        deny("implementers must scope file commands below conformance/probes, conformance/goldens/<Module>, or Sources/, without a wildcard or brace that is expanded above them, so the holdout is not read (PROMPT.md §7.4).")


def check_write(event, role, path):
    base = event.get("cwd") or ROOT
    r = rel(path, base)
    if role == PLANNER:
        # Its two files in the root worktree; never a shard's copy or a file outside the repository.
        if not path or not planner_may_write(os.path.join(base, path)):
            deny(PLANNER_MESSAGE)
        return
    if os.path.isabs(r):
        return  # outside the repository
    if PROMPT_PATH.search(r):
        deny("PROMPT.md must not be modified (PROMPT.md §2.4). Write interpretations in PROMPT_AMENDMENTS.md.")
    if IMAGE_PATH.search(r):
        deny("image files must not be written into conformance/ or docs/ (PROMPT.md §7.8).")
    if GOLDEN_PATH.search(r):
        deny("goldens and judge outputs are written only by the oracle daemon and the comparator, never by hand (PROMPT.md §2.3 item 3).")
    if changes_no_probes(role) and PROBE_PATH.search(r):
        deny("implementers and fixers must not change probes; fix the implementation (PROMPT.md §2.3 item 3).")
    if os.path.basename(r) == "AGENTS.md":
        deny("AGENTS.md must not be created (PROMPT.md §8.3).")
    protected = protected_for(role)
    if protected and protected.search(r):
        deny("only the supervisor and rule-amend edit CLAUDE.md, RULEBOOK.md, and PROMPT_AMENDMENTS.md, and only critical-path roles edit .claude/, harness/, tools/, Makefile, or Package.swift (PROMPT.md §8.3, §4.4.2).")
    if is_implementer(role) and HOLDOUT_PATH.search(r):
        deny("implementers must not touch the holdout (PROMPT.md §7.4).")
    if role not in PRIVILEGED_ROLES and in_root_worktree(os.path.dirname(os.path.join(base, path))):
        deny("workers edit files only inside their shard worktree (.worktrees/shard-<n>/), never in the root worktree (PROMPT.md §4.5).")


def check_read(event, role, path, recursive):
    base = event.get("cwd") or ROOT
    if SDK_PATH.search(path or ""):
        deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
    if is_implementer(role):
        r = rel(path, base) if path else rel(base, base)
        if HOLDOUT_PATH.search(r + "/"):
            deny("implementers must not read conformance/holdout/, its goldens, or the oracle's queue, which names holdout probes (PROMPT.md §7.4, RULEBOOK R56).")
        if recursive and exposes_holdout(r):
            deny("implementers must give searches a path below conformance/probes, conformance/goldens/<Module>, or Sources/ so the holdout is not read (PROMPT.md §7.4).")


def main():
    try:
        event = json.load(sys.stdin)
        if not isinstance(event, dict):
            raise ValueError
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
    elif role == PLANNER and tool in {"Task", "Agent"}:
        deny("the planner launches no agent; the supervisor launches what the planner queues (PROMPT_AMENDMENTS item 35 (a)).")
    elif tool == "Read":
        check_read(event, role, inp.get("file_path") or "", False)
    elif tool in {"Grep", "Glob"}:
        check_read(event, role, inp.get("path") or "", True)
        pattern = (inp.get("glob") or "") + " " + ((inp.get("pattern") or "") if tool == "Glob" else "")
        if is_implementer(role) and re.search(r"holdout|(^|[/\s{,])\.\.(/|$)|\boracle/queue\b", pattern, re.I):
            deny("implementers must not read conformance/holdout/ or its goldens (PROMPT.md §7.4).")
        if re.search(APPLE_PLACE + r"|\.swiftinterface|\.tbd\b", pattern):
            deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
    elif tool in {"WebFetch", "WebSearch"}:
        target = " ".join(str(inp.get(k) or "") for k in ("url", "query"))
        if FORBIDDEN_SOURCE.search(target):
            deny("that source is an SDK copy or a third-party reimplementation of Apple frameworks (PROMPT.md §2.1 item 2, §2.2 item 1).")
    sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except Exception as error:  # a bug in the hook must not open the gate
        sys.stderr.write("REJECTED by .claude/hooks/pretool.py: the hook failed (%s: %s); failing closed.\n" % (type(error).__name__, error))
        sys.exit(2)
