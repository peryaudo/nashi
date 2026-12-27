#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Pre-tool-use hook enforcing PROMPT.md §2 and §8.3.

Reads the hook event JSON on stdin. Exit 0 allows the call; exit 2 rejects it and the reason on
stderr is returned to the agent. Malformed input is rejected.

The hook stops mistakes by cooperating agents; it parses shell text heuristically and is not a
sandbox. The judges (make check at landing, adversarial review, the nightly) are the second line.
"""
import ast
import contextlib
import fnmatch
import getopt
import json
import os
import re
import shlex
import shutil
import stat
import sys
from urllib.parse import unquote, urlsplit

sys.dont_write_bytecode = True
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "..", "harness"))
from checkout_env import may_read_transcripts, transcript_roots
from rebase_forms import REBASE_CONTEXT_OPTIONS, REBASE_FIXED_OPTIONS, REBASE_SHELL_SYNTAX
from role_read_forms import (JSON_READER, LITERAL_PROGRAM, ORACLE, RECORDING, REPLAY_OUTPUT,
                             json_read, role_paths, scoped_reads)

ROOT = os.path.realpath(os.environ.get("CLAUDE_PROJECT_DIR") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))

IMAGE_EXT = r"\.(png|jpe?g|gif|webp|heic|heif|tiff?|bmp|ico|icns)$"
IMAGE_PATH = re.compile(r"(^|/)(conformance/(?!fixtures/)|docs/)(.*/)?[^/]*" + IMAGE_EXT, re.I)
IMAGE_DIR = re.compile(r"(^|/)(conformance(?!/fixtures)|docs)(/|$)")
# What implementers must not read: the holdout, its goldens, the oracle daemon's copies of both
# (below holdout-named directories), and the oracle's queue, whose jobs name holdout probes.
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
RG_SHORT_SWITCHES = frozenset(".0abcFhHiIlLnoNpqPsSuUvVwxz")
GREP_SHORT_SWITCHES = frozenset("abchHiIlLnOoqrsRuvVwxzZEFGPyU")
GOLDEN_PATH = re.compile(r"(^|/)conformance/(goldens/|(?:PASSING|VARYING)\.txt$|STATUS\.json$|quarantine\.txt$)")
# Oracle recordings of an item's own test app (harness/app-recordings.md).
RECORDING_PATH = re.compile(r"^Tests/(?:.*/)?(?:recorded-trees|recorded-pixels|(?:[^/]*\.)?recorded-launch)\.json$", re.I)
RECORDING_MESSAGE = "only the flow writes the oracle's recordings of a test app (harness/app-recordings.md, PROMPT.md §2.3 item 3)."
PROBE_PATH = re.compile(r"(^|/)conformance/(probes|holdout|regressions)/")
# Rules reserved for the planner and console, and what a worker edits only in an item worktree whose id
# is under harness/ (slug harness_*), the items harness/land lets change a judge.
RULES_PROTECTED = re.compile(r"(^|/)(CLAUDE\.md|PROMPT\.md)$")
HARNESS_PROTECTED = re.compile(r"(^|/)(\.claude/|harness/|tools/|Makefile$|Package\.swift$)")
RULES_MESSAGE = "only the planner and console edit PROMPT.md and CLAUDE.md (PROMPT.md §2.4)."
HARNESS_MESSAGE = "workers edit .claude/, harness/, tools/, Makefile, or Package.swift only in the worktree of a fix item whose id is under harness/ (PROMPT.md §8.3)."
# Locations of Apple's SDK, Xcode, and simulator runtimes, and API-description files inside them.
# Start the Xcode.app match at the last Xcode in the component to bound scanning.
APPLE_PLACE = r"(\.sdk(/|$)|Xcode(?:(?!Xcode)[^/\s])*\.app|CoreSimulator|\.simruntime|iPhone(OS|Simulator)\.platform|/Library/Developer|/Applications/Xcode)"
# With search(), matching one letter before the suffix covers every longer letter run.
SDK_PATH = re.compile(APPLE_PLACE + r"|xcrun\s+--show-sdk|[A-Za-z]\.framework/\S|(^|/)(UIKit|SwiftUI|SwiftData|UserNotifications|Foundation|CoreGraphics|ImageIO|QuartzCore|CoreText|Combine)[^/]*\.(swiftinterface|tbd)$")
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
PRIVILEGED_ROLES = {"", "console"}
# The Fable roles run no build, test, or oracle request: their contexts are large and must not wait.
FABLE_ROLES = {"planner", "spec-author", "reviewer"}
FABLE_PROGRAMS = {"make", "swiftc", "check-suites", "tools/build", "tools/conform", "toolchain/build",
                  "harness/oracle-request", "harness/land", "harness/long-run"}
LONG_RUN_ROLES = {"implementer", "probe-author"}
MAX_TIMEOUT_MS = 240000
# Files the planner may write in the root checkout.
PLANNER = "planner"
PLANNER_WRITES = {"BACKLOG.md", "DECISIONS.md", "PROMPT.md", "CLAUDE.md"}
BACKLOG_PATH = re.compile(r"^BACKLOG\.md(?:/|$)")
BACKLOG_MESSAGE = "BACKLOG.md is the planner's file. Workers may not change or commit it."
PLANNER_DISCARD = {"/dev/null"}
# The dispatcher runs the loop. Workers start and steer no item, flow or agent session.
LOOP_PROGRAMS = {"tools/dispatch", "harness/run-flow", "harness/agent-run"}
LOOP_MESSAGE = "a worker starts and steers no item, flow or agent session; the dispatcher does (PROMPT.md §4)."
DEV_MESSAGE = "./dev starts the loop and its console; the human runs it, never an agent (PROMPT.md §4.6)."
FABLE_MESSAGE = "the planner, the spec author, and the reviewer run no build, test, or oracle request; the flow does (PROMPT.md §4)."
# The reviewer's Write tool writes the review findings file of an existing item worktree
# (harness/review-findings.md) and nothing else; Edit, MultiEdit and NotebookEdit are refused it. Its
# Bash is held only to the rules of every agent and every Fable role: that it writes nothing else by
# a shell command is a rule of its definition (.claude/agents/nashi-reviewer.md), not of this hook.
REVIEWER = "reviewer"
REVIEW_FINDINGS = re.compile(r"\A\.worktrees/[^/]+/conformance/holdout/\.review-findings\.json\Z")
REVIEWER_MESSAGE = "the reviewer edits nothing; its Write tool writes only .worktrees/<slug>/conformance/holdout/.review-findings.json of an existing item worktree (harness/review-findings.md)."
PLANNER_MESSAGE = "the planner writes only BACKLOG.md, DECISIONS.md, PROMPT.md and CLAUDE.md in the root checkout (PROMPT.md §4)."


UNREADABLE_TARGET_MESSAGE = ("the hook cannot read what this command writes, and its directory is the root checkout; "
                             "change into your item worktree (cd .worktrees/<slug>) first (PROMPT.md §4).")
GOLDEN_MESSAGE = "goldens and judge outputs are written only by the oracle daemon and the comparator, never by hand (PROMPT.md §2.3 item 3)."
# The hook reads Python's `open(` near a golden's path as a write, so a script gets the records on standard input.
GOLDEN_READ_FORM = f"cat conformance/goldens/<Module>/<Area>/<probe>.json | {JSON_READER}"
WORKER_WRITE_MESSAGE = "workers write and commit only inside their item worktree (.worktrees/<slug>/), never in the root checkout (PROMPT.md §4)."


class Quoted(str):
    """A word that was quoted or escaped: it is no shell operator and starts no comment."""


class Rejection(Exception):
    def __init__(self, reason, journal_message):
        super().__init__(reason)
        self.journal_message = journal_message or reason


def deny(reason, *, journal_message=None):
    raise Rejection(reason, journal_message)


def role_of(event):
    """Role of the caller: its agent type without "nashi-". The main session is "" or, started with
    --agent, "console"; a subagent (it has an agent_id) is never either, whatever type it claims."""
    role = (event.get("agent_type") or "").strip().lower()
    role = role[len("nashi-"):] if role.startswith("nashi-") else role
    return "subagent" if event.get("agent_id") and role in PRIVILEGED_ROLES else role


def is_implementer(role):
    return role == "implementer"


def slug_of(path, base):
    """Slug of the item worktree path lies in, or "" outside .worktrees/."""
    real = os.path.realpath(os.path.normpath(path if os.path.isabs(path) else os.path.join(base, path)))
    m = re.match(r"^\.worktrees/([^/]+)(/|$)", os.path.relpath(real, ROOT)) if real.startswith(ROOT + os.sep) else None
    return m.group(1) if m else ""


def implementer_read_scope(cwd):
    if slug_of(".", cwd).startswith("harness_"):
        return "harness/, tools/, .claude/, or an explicit file outside the holdout"
    return "conformance/probes/, conformance/goldens/<Module>/, or Sources/"


def read_form(role, cwd, kind):
    return scoped_reads(*role_paths(role, cwd))[kind]


def deny_with_form(message, form):
    deny(f"{message} Example: `{form}`.", journal_message=message)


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


def is_backlog(path, base):
    # Check the directory entry as well as the target of any symlink.
    absolute = os.path.abspath(os.path.join(base, path))
    lexical = os.path.relpath(absolute, ROOT)
    lexical = re.sub(r"^\.worktrees/[^/]+/", "", lexical)
    return BACKLOG_PATH.match(lexical) or BACKLOG_PATH.match(rel(path, base))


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
        shell_programs = SHELLS | REMOTE_TOOLS
        to_shell = any(os.path.basename(w) in shell_programs for w in feeder)
        if not to_shell:
            to_shell = any(program(words)[1] in shell_programs
                           for words, _, _, _ in simple_commands(line[:m.start()]))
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


# Keep operators separate and adjacent quoted fragments in the same shell word.
SHELL_TOKEN = re.compile(
    r"""[ \t\r]+|[;&|()<>\n]+|(?:'[^']*'|"(?:[^"\\]|\\.)*"|\\.|[^ \t\r\n;&|()<>'"\\])+""",
    re.DOTALL,
)


def lex(text):
    """Tokens of a shell line with quotes kept; None if the quoting is unbalanced."""
    tokens = []
    end = 0
    for match in SHELL_TOKEN.finditer(text):
        if match.start() != end:
            return None
        end = match.end()
        token = match.group()
        if token.strip(" \t\r"):
            tokens.append(token)
    return tokens if end == len(text) else None


def shell_operand(words, start):
    """Index and kind of the script or command supplied to a shell."""
    options = iter(range(start + 1, len(words)))
    for i in options:
        word = words[i]
        if word == "--":
            return i + 1, False
        if re.fullmatch(r"-[a-zA-Z]*c[a-zA-Z]*", word):
            return i + 1, True
        if word in {"-o", "+o", "-O", "+O", "--rcfile", "--init-file"}:
            next(options, None)
        elif not word.startswith(("-", "+")):
            return i, False
    return len(words), False


def simple_commands(command, depth=0, scope=(), executable=True):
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
    current_scope = scope
    piped = False
    for tok in tokens:
        if tok in SEPARATORS or (tok in RESERVED and not current) or (tok and set(tok) <= set(";&|()\n")):
            if current:
                commands.append((current, current_scope, piped))
            piped = bool(re.fullmatch(r"\|&?\n*", tok)) or (not current and piped and tok == "\n")
            current = []
            for separator in tok:
                if separator == "(":
                    current_scope += (object(),)
                elif separator == ")" and current_scope != scope:
                    current_scope = current_scope[:-1]
            continue
        literal = bool(re.fullmatch(r"'[^']*'", tok))
        # Expansion or redirection can change the search's operands or stdin.
        if piped and not literal and (
                re.search(r"[$`<>]", tok) or
                (not re.fullmatch(r'"(?:[^"\\]|\\.)*"', tok) and re.search(r"[*?\[{~]", tok))):
            piped = False
        word = tok
        if any(quote in tok for quote in ("'", '"', "\\")):
            try:
                word, = shlex.split(tok)
            except ValueError:
                pass
        if not literal and depth < 4:
            for inner in re.findall(r"\$\(((?:[^()]|\([^()]*\))*)\)|`([^`]*)`", word):
                nested.append(inner[0] or inner[1])
        current.append(word if word == tok else Quoted(word))
    if current:
        commands.append((current, current_scope, piped))
    result = []
    for words, current_scope, piped in commands:
        result.append((words, current_scope, executable, piped))
        start, prog = program(words)
        payload = start + 3
        if executable and depth < 4 and prog == "long-run" and words[start + 1:start + 2] == ["start"] and payload < len(words):
            args = words[payload:]
            command = args[0] if len(args) == 1 and " " in args[0] else shlex.join(args)
            result.extend(simple_commands(command, depth + 1, current_scope + (object(),)))
        for i, w in enumerate(words):
            shell = os.path.basename(w)
            if shell in SHELLS - {"source", "."} and depth < 4:
                operand, is_command = shell_operand(words, i)
                for j in range(i + 1, len(words)):
                    arg = words[j]
                    actual = executable and i == start and (shell == "eval" or (j == operand and is_command))
                    # Keep examining the other shell arguments for the existing conservative rules.
                    legacy = not arg.startswith("-") and (" " in arg or ";" in arg or shell == "eval")
                    if legacy or actual:
                        result.extend(simple_commands(arg, depth + 1, current_scope + (object(),), actual))
    for inner in nested:
        result.extend(simple_commands(inner, depth + 1, scope + (object(),), executable))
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


def rebase_worktree():
    return os.path.join(ROOT, ".worktrees", os.environ["NASHI_ITEM"].replace("/", "_"))


def rebase_path_deny(rule):
    assigned = ", ".join(json.loads(os.environ["NASHI_REBASE_PATHS"]))
    message = "during a rebase resolution, use only the paths assigned to this role"
    deny(f"during a rebase resolution, path rule: {rule}; the assigned paths are {assigned}; {message}",
         journal_message=message)


def check_owned_path(path, cwd, *, read=False, link_entry=False):
    worktree = rebase_worktree()
    allowed = {os.path.join(worktree, name) for name in json.loads(os.environ["NASHI_REBASE_PATHS"])}
    if read:
        allowed.update(json.loads(os.environ.get("NASHI_REBASE_INPUTS", "[]")))
    target = os.path.abspath(os.path.join(cwd, path))
    parent = os.path.dirname(target)
    if (".." in path.split("/") or os.path.realpath(cwd) != cwd
            or target not in allowed or os.path.realpath(parent) != parent):
        rebase_path_deny(f"{path!r} is not an assigned path written directly")
    try:
        mode = os.lstat(target).st_mode
    except FileNotFoundError:
        return
    if not stat.S_ISREG(mode) and not (link_entry and stat.S_ISLNK(mode)):
        rebase_path_deny(f"{path!r} is not a regular file")



REBASE_GIT_OPTIONS = {
    "status": {"--short", "-s", "--porcelain", "--porcelain=v1", "--no-renames"},
    "diff": {"--cached", "--staged", "--base", "--ours", "--theirs", "--cc",
             "--no-color", "--no-ext-diff", "--no-textconv", "--no-renames", "--name-only", "--stat",
             "HEAD", "REBASE_HEAD", "REBASE_HEAD^"},
    "ls-files": {"--stage", "-s", "--unmerged", "-u"},
    "checkout": {"--ours", "--theirs"},
    "restore": {"--ours", "--theirs", "--worktree", "-W"},
}
REBASE_FILE_OPTIONS = {
    "cat": {"-n"}, "head": {"-n"}, "tail": {"-n"}, "nl": {"-ba"}, "wc": {"-l", "-c"},
    "stat": set(), "cmp": {"-s"}, "diff": {"-u"}, "cp": set(), "rm": {"-f"}, "tee": {"-a"},
}


def check_rebase_git(args, cwd):
    if cwd != rebase_worktree():
        deny("during a rebase resolution, run Git from the item worktree")
    while args and args[0] in {"--no-optional-locks", "--literal-pathspecs", "--no-pager"}:
        args = args[1:]
    if not args:
        deny("during a rebase resolution, give a Git command scoped to the assigned paths")
    sub, *rest = args
    if sub == "show" and rest and re.fullmatch(r":[123]:.+", rest[0]):
        path = rest[0][3:]
        if rest[1:] not in ([], ["--"], ["--", path]):
            deny("during a rebase resolution, show one assigned index-stage file")
        if path not in json.loads(os.environ["NASHI_REBASE_PATHS"]):
            rebase_path_deny(f"{path!r} is not an assigned index-stage path")
        return
    if sub == "diff" and rest[:2] == ["--no-ext-diff", "--no-textconv"] and len(rest) == 4:
        ours, theirs = rest[2:]
        # During a rebase stage 1 is the base, 2 main's side and 3 the worker's own.
        if (ours[:3], theirs[:3]) in {(":1:", ":2:"), (":1:", ":3:"), (":2:", ":3:")} and ours[3:] == theirs[3:]:
            if ours[3:] not in json.loads(os.environ["NASHI_REBASE_PATHS"]):
                rebase_path_deny(f"{ours[3:]!r} is not an assigned index-stage path")
            return
    if sub not in REBASE_GIT_OPTIONS or "--" not in rest:
        deny("during a rebase resolution, the flow owns Git's index and rebase. Scope Git output to assigned paths")
    split = rest.index("--")
    options, paths = rest[:split], rest[split + 1:]
    if (not paths or any(option not in REBASE_GIT_OPTIONS[sub] for option in options)
            or sub in {"checkout", "restore"} and sum(option in {"--ours", "--theirs"} for option in options) != 1):
        deny("during a rebase resolution, use explicit worktree paths and scoped Git options")
    for path in paths:
        if path.startswith((":", "/")) or any(part in ("", "..") for part in path.split("/")):
            deny("during a rebase resolution, give literal relative Git paths")
        check_owned_path(path, cwd, link_entry=sub != "diff")


REBASE_QUOTED_WORD = r"""(?:'[^']*'|"[^"\x24\x60\\]*")"""
REBASE_PATH_WORD = r"(?:[a-zA-Z0-9_./+@%-]|" + REBASE_QUOTED_WORD + r")+"


# A search pattern: in double quotes a backslash stays only where the shell leaves it as it is.
REBASE_PATTERN_WORD = r"""(?:'[^']*'|"(?:[^"\x24\x60\\]|\\[^\x24\x60"\\\n])*")"""
# sed's text addresses end at the first slash that no backslash precedes.
REBASE_SED_ADDRESS = r"/(?:[^/\\\n']|\\[^\n'])+/"
REBASE_SED_SCRIPT = (r"""(['"])[0-9]+,[0-9]+p(?:;[0-9]+,[0-9]+p)*\1|[0-9]+,[0-9]+p|'[0-9]+p'|"[0-9]+p\""""
                     + rf"|'{REBASE_SED_ADDRESS},(?:{REBASE_SED_ADDRESS}|\$)p'")
# rg's -E names an encoding and takes a value, so it is not among rg's switches.
REBASE_SEARCH_SWITCHES = {"grep": "nEFicw", "rg": "nFicw"}
REBASE_READ_PROGRAMS = {"cat", "head", "tail", "nl", "wc", "stat", "cmp", "diff", "git", "echo", "printf", "pwd"}
REBASE_GIT_READS = {"status", "diff", "ls-files", "show"}
REBASE_GIT_GLOBALS = {"--no-optional-locks", "--literal-pathspecs", "--no-pager"}
REBASE_SEARCH_MESSAGE = "during a rebase resolution, use a quoted search pattern or a literal sed range and assigned files"
REBASE_JOIN_MESSAGE = "during a rebase resolution, join or pipe only admitted reads"


def rebase_search_deny(rule):
    deny(f"during a rebase resolution, {rule}; {REBASE_SEARCH_MESSAGE}", journal_message=REBASE_SEARCH_MESSAGE)


def rebase_join_deny(rule):
    deny(f"during a rebase resolution, {rule}; {REBASE_JOIN_MESSAGE}", journal_message=REBASE_JOIN_MESSAGE)


def check_rebase_search_options(prog, args):
    """Takes the reading options off the front of args."""
    switches = REBASE_SEARCH_SWITCHES[prog]
    normalized = []
    grouped = []
    numbered = False
    while args and args[0].startswith("-"):
        option = args.pop(0)
        if option == "--":
            args.insert(0, option)
            break
        name, equals, count = option.partition("=")
        cluster = re.fullmatch(rf"-([{switches}]*)(?:([ABC])([0-9]*))?", option)
        if name in REBASE_CONTEXT_OPTIONS and name.startswith("--"):
            normalized.append(option)
            if not equals:
                count = args.pop(0) if args else ""
                normalized.append(count)
        elif cluster and option != "-":
            letters, context, count = cluster.groups()
            if len(letters) + bool(context) > 1:
                grouped.append(option)
            normalized.extend("-" + letter for letter in letters)
            numbered = numbered or "n" in letters or "c" in letters
            if not context:
                continue
            normalized.append("-" + context + count)
            if not count:
                count = args.pop(0) if args else ""
                normalized.append(count)
        elif option in REBASE_FIXED_OPTIONS:
            normalized.append(option)
            continue
        else:
            rebase_search_deny(f"option rule: {option} is not an admitted option of {prog}")
        if not re.fullmatch(r"[0-9]+", count):
            rebase_search_deny(f"option rule: {option} needs a literal count of context lines")
    problems = []
    if grouped:
        problems.append(f"{', '.join(grouped)} groups search options")
    if not numbered:
        problems.append(f"{prog} needs -n or -c")
        normalized.insert(0, "-n")
    if problems:
        example = " ".join([prog, *normalized, *args])
        instruction = "write them apart as" if grouped else "use"
        rebase_search_deny(f"option rule: {'; '.join(problems)}; {instruction} `{example}`")


def check_rebase_search(tokens, cwd):
    prog, *args = tokens
    if prog == "sed":
        if args[:1] != ["-n"]:
            rebase_search_deny("option rule: sed takes -n first and no other option")
        if len(args) > 1 and args[1].startswith("-"):
            rebase_search_deny(f"option rule: {args[1]} is not an admitted option of sed")
        if len(args) < 2 or not re.fullmatch(REBASE_SED_SCRIPT, args[1]):
            rebase_search_deny("range rule: give '<line>p', '<first>,<last>p', '/<text>/,/<text>/p' or "
                               "'/<text>/,$p', and no other sed command")
        paths = args[2:]
    else:
        check_rebase_search_options(prog, args)
        end_options = args[:1] == ["--"]
        if end_options:
            args.pop(0)
        if not args or not re.fullmatch(REBASE_PATTERN_WORD, args[0]):
            rebase_search_deny("pattern quoting rule: quote the pattern in '...', or in \"...\" without $, a backquote "
                               "or a backslash before $, a backquote, \", \\ or a newline")
        if not end_options and args[0][1:-1].startswith("-"):
            rebase_search_deny("pattern rule: put -- before a pattern that starts with -")
        paths = args[1:]
    if not paths:
        rebase_search_deny("path rule: name an assigned file")
    for path in paths:
        if not re.fullmatch(REBASE_PATH_WORD, path):
            rebase_search_deny(f"path rule: {path} is not a literal path")
        path = shlex.split(path)[0]
        if not path or path.startswith("-"):
            rebase_search_deny("option rule: options stand before the pattern or range")
        check_owned_path(path, cwd, read=True)


def split_rebase_line(line):
    """The commands that ; or && join, each as the commands that | joins; quoted operators split nothing."""
    if lex(line) is None:
        return [[line]]
    groups, start = [[]], 0
    for match in SHELL_TOKEN.finditer(line):
        if match.group() in {";", "&&", "|"}:
            groups[-1].append(line[start:match.start()].strip(" \t"))
            if match.group() != "|":
                groups.append([])
            start = match.end()
    groups[-1].append(line[start:].strip(" \t"))
    return groups


@contextlib.contextmanager
def naming_refused_command(command):
    try:
        yield
    except Rejection as error:
        rule = str(error).removeprefix("during a rebase resolution, ")
        deny(f"during a rebase resolution, refused command `{command}`: {rule}",
             journal_message=error.journal_message)


def check_rebase_filter(command):
    tokens = lex(command) or []
    if tokens == ["wc", "-l"]:
        return
    if (tokens[:1] in (["head"], ["tail"])
            and (len(tokens) == 3 and tokens[1] == "-n" and re.fullmatch(r"[0-9]+", tokens[2])
                 or len(tokens) == 2 and re.fullmatch(r"-n?[0-9]+", tokens[1]))):
        return
    rebase_join_deny("pipe rule: only head -n <lines>, tail -n <lines> or wc -l may follow a pipe")


def check_rebase_bash(raw, cwd):
    raw = raw.strip(" \t\n")
    header, newline, body = raw.partition("\n")
    heredoc = re.search(r"<<[ \t]*'([a-zA-Z_][a-zA-Z0-9_]*)'[ \t]*$", header)
    if heredoc:
        lines = body.split("\n")
        if not newline or lines[-1] != heredoc[1] or lines.count(heredoc[1]) != 1:
            with naming_refused_command(header):
                deny("during a rebase resolution, use a single quoted here-document")
        header = header[:heredoc.start()]
    elif newline:
        header = raw
    groups = split_rebase_line(header)
    if groups[0][0].startswith("cd "):
        prefix = groups[0][0]
        with naming_refused_command(prefix):
            if len(groups[0]) > 1:
                rebase_join_deny("pipe rule: cd is no read to pipe")
            if "\n" in prefix or re.search(r"[;&|()$\x60*?\[\]{}~\\#\r]", prefix):
                deny("during a rebase resolution, use the literal item worktree directory")
            directory = shlex.split(prefix)[1:]
            if directory[:1] == ["--"]:
                directory = directory[1:]
            if (len(directory) != 1 or not directory[0].startswith(("/", "./"))
                    or ".." in directory[0].split("/")
                    or os.path.abspath(os.path.join(cwd, directory[0])) != rebase_worktree()
                    or os.path.realpath(rebase_worktree()) != rebase_worktree()):
                deny("during a rebase resolution, use the item worktree directory")
        cwd = rebase_worktree()
        groups = groups[1:]
        if not groups:
            if heredoc:
                deny("during a rebase resolution, use an explicit file command")
            return
    joined = len(groups) > 1 or len(groups[0]) > 1
    if joined and heredoc:
        with naming_refused_command(header):
            rebase_join_deny("redirection rule: a joined or piped command takes no here-document")
    for command, *filters in groups:
        with naming_refused_command(command):
            check_rebase_command(command, cwd, newline=bool(newline), heredoc=bool(heredoc), joined=joined)
        for index, filtered in enumerate(filters):
            with naming_refused_command(filtered):
                if index:
                    rebase_join_deny("pipe rule: one pipe at most follows a read")
                check_rebase_filter(filtered)


def check_rebase_command(header, cwd, *, newline, heredoc, joined):
    tokens = lex(header)
    if joined:
        if not tokens:
            rebase_join_deny("joined command rule: an empty command is no read")
        if any(set(token) <= set("<>&|") and set(token) & set("<>") for token in tokens):
            rebase_join_deny("redirection rule: a joined or piped command takes no redirection")
        program = tokens[0]
        if program not in REBASE_READ_PROGRAMS | {"grep", "rg", "sed"}:
            rebase_join_deny(f"joined command rule: {program} is no read")
        if program == "git":
            subcommand = next((word for word in tokens[1:] if word not in REBASE_GIT_GLOBALS), "")
            if subcommand not in REBASE_GIT_READS:
                rebase_join_deny(f"joined command rule: git {subcommand} is no read")
    if tokens and tokens[0] in {"grep", "rg", "sed"}:
        if heredoc or "\r" in re.sub(REBASE_PATTERN_WORD, "", header):
            deny("during a rebase resolution, search and print assigned files directly")
        check_rebase_search(tokens, cwd)
        return
    if newline and not heredoc:
        deny("during a rebase resolution, use one explicit file command at a time")
    if re.search(REBASE_SHELL_SYNTAX, header):
        deny("during a rebase resolution, use literal paths and a single file command")
    if not tokens:
        deny("during a rebase resolution, use an explicit file command")
    args = []
    while tokens:
        word = tokens.pop(0)
        if word in {"<", ">", ">>"}:
            if not tokens or tokens[0].startswith(("<", ">")):
                deny("during a rebase resolution, redirections require assigned paths")
            check_owned_path(shlex.split(tokens.pop(0))[0], cwd, read=word == "<")
        elif word.startswith(("<", ">")):
            deny("during a rebase resolution, use explicit file redirections")
        else:
            args.append(shlex.split(word)[0])
    if not args:
        deny("during a rebase resolution, use an explicit file command")
    prog, *args = args
    if prog == "git":
        check_rebase_git(args, cwd)
        return
    if prog in {"echo", "printf"} or (prog == "pwd" and not args):
        return
    if prog not in REBASE_FILE_OPTIONS:
        deny("during a rebase resolution, use edit tools or file commands with explicit paths")
    while args and args[0].startswith("-") and args[0] != "-":
        option = args.pop(0)
        if option == "--":
            break
        if option not in REBASE_FILE_OPTIONS[prog]:
            scoped = "during a rebase resolution, use explicit file commands with scoped options"
            deny(f"during a rebase resolution, option rule: {option} is not an admitted option of {prog}; {scoped}",
                 journal_message=scoped)
        if option == "-n" and prog in {"head", "tail"}:
            if not args or not args.pop(0).isdigit():
                deny("during a rebase resolution, give a literal line count")
    if prog == "cp" and len(args) != 2:
        deny("during a rebase resolution, copy one file to an assigned path")
    for index, path in enumerate(args):
        if path.startswith("-") and path != "-":
            deny("during a rebase resolution, options must precede file paths")
        if path != "-" or prog in {"cp", "rm", "tee", "stat"}:
            read = prog not in {"rm", "tee"} and not (prog == "cp" and index == 1)
            check_owned_path(path, cwd, read=read, link_entry=prog == "rm")


def check_hooks_kept(args, sub, rest):
    """Refuses what would commit past harness/git-hooks, which keeps a private app's text out of history."""
    words = args[:len(args) - len(rest)] + (rest if sub == "config" else [])
    skips = any(re.search(r"(?i)^core\.hookspath(=|$)", word) for word in words)
    if sub == "commit":
        # A short cluster ends at the first option that takes the rest of the word as its value.
        skips = skips or any(long_opt(f, "--no-verify") or re.match(r"^-[^-mFCct=]*n", f) for f in rest)
    if skips:
        deny("workers commit only through the repository's git hooks: no --no-verify, -n or core.hooksPath (PROMPT.md §2.4).")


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
    if sub in {"filter-branch", "filter-repo", "replace", "gc", "prune"}:
        deny("git %s rewrites or discards history and is prohibited (PROMPT.md §2.4)." % sub)
    if sub == "rebase" and in_root_worktree(directory):
        deny("git rebase is allowed on item branches only, never in the root checkout: main's history is not rewritten (PROMPT.md §2.4).")
    if sub == "pull" and (has("--rebase") or "-r" in flags or worker):
        deny("git pull is prohibited here; main moves only by harness/land (PROMPT.md §2.4).")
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
    if sub in {"clone", "fetch", "submodule", "ls-remote"} and any(FORBIDDEN_SOURCE.search(a) for a in rest):
        deny("that repository is an SDK copy or a third-party reimplementation of Apple frameworks (PROMPT.md §2.1 item 2, §2.2 item 1).")
    if worker:
        check_hooks_kept(args, sub, before_dashes)
        if sub == "worktree" and rest and rest[0] in {"add", "remove", "prune", "move"}:
            deny("worktrees are managed by harness/item only (PROMPT.md §4).")
        if sub in {"merge", "cherry-pick", "am"} and not has("--abort"):
            deny("workers do not merge; changes reach main only through harness/land (PROMPT.md §4).")
        if sub in {"commit", "add", "rm", "mv", "revert"} and in_root_worktree(directory):
            deny("workers write and commit only inside their item worktree (.worktrees/<slug>/), never in the root checkout (PROMPT.md §4).")
        if sub == "commit" and slug_of(".", directory):
            paths = rest[len(before_dashes) + 1:] if "--" in rest else []
            if any(is_backlog(p, directory) for p in (paths or rest)):
                deny(BACKLOG_MESSAGE)
            if (not paths or has("--pathspec-from-file") or has("--interactive") or has("--patch")
                    or any(re.fullmatch(r"-[a-zA-Z]*[ip][a-zA-Z]*", f) for f in flags)
                    or any(p.startswith(":") or SHELL_PATTERN.search(p)
                           or rel(p, directory) == "." for p in paths)):
                deny_with_form("workers commit only literal files by explicit path after `--`. " + BACKLOG_MESSAGE,
                               read_form(role, directory, "commit"))
        if sub in {"rm", "mv", "restore", "checkout", "update-index"} and any(
                is_backlog(p, directory) for p in rest):
            deny(BACKLOG_MESSAGE)
    if is_implementer(role):
        patch_view = sub in {"show", "diff", "grep"} or (sub == "log" and any(f in {"-p", "-u"} or long_opt(f, "--patch") or f.startswith("-S") or f.startswith("-G") for f in flags))
        if patch_view:
            pathspecs = rest[rest.index("--") + 1:] if "--" in rest else []
            if not pathspecs or any(exposes_holdout(rel(p, directory)) or re.search(r"[*?\[]", p) for p in pathspecs):
                deny(f"implementers must give git {sub} explicit pathspecs after `--` scoped to "
                     f"{implementer_read_scope(directory)} so that holdout probes are not shown (PROMPT.md §7.4).")


def redirection(word):
    """True if word is a redirection operator."""
    return bool(re.match(r"^\d*(&?[<>]+[&|]?\d*-?|<>)$", word))


TRANSCRIPT_MESSAGE = "this role must not access session transcripts (ADR-0195)."
WORKER_EXIT_MESSAGE = "workers must not access worker exit records."
TRANSCRIPT_PATH_VARS = re.compile(r"\$(?:\{(HOME|CODEX_HOME|CLAUDE_CONFIG_DIR|NASHI_RUN_DIR|NASHI_STATE_DIR)\}|(HOME|CODEX_HOME|CLAUDE_CONFIG_DIR|NASHI_RUN_DIR|NASHI_STATE_DIR)\b)")
TRANSCRIPT_GREP_TOOLS = {"rg", "ag", "grep", "egrep", "fgrep"}


def transcripts_restricted(role):
    # The runner's role still applies when Claude omits agent_type.
    return not (may_read_transcripts(role) and may_read_transcripts(os.environ.get("NASHI_ROLE", "")))


def restricted_record_roots(role):
    roots = transcript_roots() if transcripts_restricted(role) else []
    if is_implementer(role) or is_implementer(os.environ.get("NASHI_ROLE", "")):
        # Protect the sealed input directory and its recursive ancestors (harness/agent-step.md).
        for state in {os.path.join(ROOT, "harness", "state"), os.environ.get("NASHI_STATE_DIR")} - {None, ""}:
            sealed = os.path.abspath(os.path.join(state, "task-inputs", "conformance", "holdout"))
            if os.path.lexists(sealed):
                roots.extend(dict.fromkeys((sealed, os.path.realpath(sealed))))
    readers = PRIVILEGED_ROLES | {PLANNER}
    if role not in readers or os.environ.get("NASHI_ROLE", "") not in readers:
        # Protect both stable exit records and any earlier run-local records.
        for state in {os.path.join(ROOT, "harness", "state"), os.environ.get("NASHI_STATE_DIR")} - {None, ""}:
            records = os.path.join(state, "worker-exits")
            if os.path.lexists(records):
                roots.append(records)
            for collection in ("runs", "history"):
                directory = os.path.join(state, collection)
                try:
                    runs = os.listdir(directory)
                except (FileNotFoundError, NotADirectoryError):
                    # No exit records can exist below a missing directory or a file.
                    continue
                for run in runs:
                    record_dir = os.path.join(directory, run, "worker-exits")
                    if os.path.lexists(record_dir):
                        roots.append(record_dir)
        if run := os.environ.get("NASHI_RUN_DIR"):
            roots.append(os.path.join(run, "worker-exits"))
    return sorted({os.path.abspath(root) for root in roots} | {os.path.realpath(root) for root in roots})


def transcript_path(path, cwd):
    if path.startswith("file://"):
        path = unquote(urlsplit(path).path)
    path = TRANSCRIPT_PATH_VARS.sub(lambda m: os.environ.get(m[1] or m[2], m[0]), path)
    return os.path.join(cwd, os.path.expanduser(path))


def brace_alternatives(path, most=64):
    """What the shell makes of the braces of a path: `{a,b}` is a and b, `{1..3}` is written `*`, and
    braces without either, like those of an awk program, stay as they are. With more than `most`
    alternatives every brace is written `*`, which covers them all."""
    pending, done = [path], set()
    while pending:
        if len(pending) + len(done) > most:
            return {re.sub(r"\{[^{}]*\}", "*", path)}
        current = pending.pop()
        brace = re.search(r"\{([^{}]*)\}", current)
        if brace is None:
            done.add(current.replace("\0", "{").replace("\1", "}"))
            continue
        inside = brace[1]
        parts = inside.split(",") if "," in inside else ["*"] if ".." in inside else ["\0" + inside + "\1"]
        pending += [current[:brace.start()] + part + current[brace.end():] for part in parts]
    return done


def check_transcript_path(path, cwd, roots, *, recursive=False, pattern=False):
    if pattern:
        # Expanded before the directory is put in front: an alternative may be an absolute path.
        for alternative in brace_alternatives(path) - {path}:
            check_transcript_path(alternative, cwd, roots, recursive=recursive, pattern=True)
    path = transcript_path(path, cwd)
    candidates = {os.path.normpath(path), os.path.realpath(path)}
    if pattern:
        # Resolve the literal prefix even when later components are wildcards.
        literal = pattern_root(path)
        if literal is not None:
            candidates.add(os.path.realpath(literal) + path[len(literal):])
    for candidate in candidates:
        for root in roots:
            if os.path.basename(root) == "worker-exits":
                message = WORKER_EXIT_MESSAGE
            elif root.endswith("/task-inputs/conformance/holdout"):
                message = "implementers must scope file commands away from sealed task inputs (PROMPT.md §7.4)."
            else:
                message = TRANSCRIPT_MESSAGE
            if (candidate == root or candidate.startswith(root + "/")
                    or recursive and root.startswith(candidate.rstrip("/") + "/")):
                deny(message)
            if pattern and SHELL_PATTERN.search(candidate):
                prefixes = [candidate[:i] for i, char in enumerate(candidate) if char == "/" and i]
                ancestors = [root[:i] for i, char in enumerate(root) if char == "/" and i]
                if (any(fnmatch.fnmatchcase(root, p) for p in [*prefixes, candidate])
                        or any(fnmatch.fnmatchcase(p, candidate) for p in ancestors)):
                    deny(message)


def check_transcript_commands(commands, cwd, roots):
    scopes = {(): cwd}
    for words, scope, _, _ in commands:
        for depth in range(1, len(scope) + 1):
            scopes.setdefault(scope[:depth], scopes[scope[:depth - 1]])
        cwd = scopes[scope]
        start, prog = program(words)
        args = words[start + 1:]
        recursive = prog in {"rg", "ag", "find", "tree", "tar", "du", "zip"} or (
            prog in SEARCHERS | {"rsync"} and any(
                a == "--recursive" or re.fullmatch(r"-[a-zA-Z]*[rR][a-zA-Z]*", a) for a in args))
        recursive |= prog in {"grep", "egrep", "fgrep"} and any(
            re.fullmatch(r"-[a-zA-Z]*drecurse", arg)
            or (arg.startswith("--dir") and arg.endswith("=recurse"))
            or ((re.fullmatch(r"-[a-zA-Z]*d", arg) or arg.startswith("--dir"))
                and args[index + 1:index + 2] == ["recurse"])
            for index, arg in enumerate(args))
        recursive |= prog in {"cp", "rsync"} and any(
            a == "--archive" or re.fullmatch(r"-[a-zA-Z]*a[a-zA-Z]*", a) for a in args)
        check_transcript_path(".", cwd, roots)
        if recursive and searches_current_directory(prog, args):
            check_transcript_path(".", cwd, roots, recursive=True)
        for word in words:
            check_transcript_path(word, cwd, roots, recursive=recursive, pattern=True)
            # Attached options and paths quoted inside an interpreter argument.
            option, equals, value = word.partition("=")
            # A filter on file names only narrows the places a search is given.
            if equals and not (prog in {"grep", "egrep", "fgrep"} and option in {"--include", "--exclude", "--exclude-dir"}):
                check_transcript_path(value, cwd, roots, recursive=recursive, pattern=True)
            for embedded in re.findall(r"""['"]([^'"\n]+)['"]""", word):
                check_transcript_path(embedded, cwd, roots, recursive=recursive, pattern=True)
        if prog == "cd":
            targets = [a for a in args if not a.startswith("-")]
            scopes[scope] = transcript_path(targets[0] if targets else "~", cwd)


def searches_current_directory(prog, args):
    if prog in TRANSCRIPT_GREP_TOOLS:
        values = {i + 1 for i, arg in enumerate(args) if arg in FILTER_OPTIONS | PATTERN_OPTIONS}
        operands = [arg for i, arg in enumerate(args) if i not in values and not arg.startswith("-")]
        return len(operands) <= (0 if any(arg in PATTERN_OPTIONS for arg in args) else 1)
    if prog == "find":
        first = next((arg for arg in args if arg not in {"-H", "-L", "-P"}), "-")
        return first.startswith("-") or first in {"!", "("}
    return prog in {"ls", "tree", "du"} and all(arg.startswith("-") for arg in args)


def search_arguments(prog, args):
    """Return search options and positional operands, excluding option values."""
    if prog == "rg":
        switches = RG_SHORT_SWITCHES
        short_values = "ABCEefgjMmrTt"
        long_values = FILTER_OPTIONS | PATTERN_OPTIONS | {"--type", "--type-not", "--type-add", "--type-clear"}
    elif prog == "ag":
        switches = ""
        short_values = "gG"
        long_values = FILTER_OPTIONS
    else:
        switches = GREP_SHORT_SWITCHES
        short_values = "ABCdDefm"
        long_values = FILTER_OPTIONS | PATTERN_OPTIONS
    flags, operands = set(), []
    words = iter(args)
    for word in words:
        if word == "--":
            operands.extend(words)
            break
        if word.startswith("--"):
            flag, equals, _ = word.partition("=")
            flags.add(flag)
            if not equals and flag in long_values:
                next(words, None)
        elif word.startswith("-") and word != "-":
            for i, letter in enumerate(word[1:], start=1):
                flag = "-" + letter
                flags.add(flag)
                if letter in short_values and i == len(word) - 1:
                    next(words, None)
                # An option that takes an argument owns the rest of the word.
                if letter not in switches:
                    break
        elif word != "-" or prog != "ag":
            operands.append(word)
    return flags, operands


INLINE_WRITES = re.compile(r"open\(|write|unlink|remove|rename|truncate|copy|move")
PATH_READS = {"read_text", "read_bytes", "exists", "stat", "lstat", "is_file", "is_dir",
              "is_symlink", "is_socket", "is_fifo", "is_block_device", "is_char_device", "readlink"}
PATH_WRITES = {"touch", "mkdir", "rmdir", "replace", "symlink_to", "hardlink_to", "chmod", "lchmod"}
OS_READS = {"access", "stat", "lstat", "readlink", "listdir", "scandir"}
OS_PATH_READS = {"exists", "lexists", "isfile", "isdir", "islink", "ismount",
                 "getsize", "getatime", "getmtime", "getctime"}
PYTHON_FILE_CALLS = re.compile(r"\bopen\s*\(|\bshutil\s*\.\s*(?:rmtree|chown|unpack_archive|make_archive)\s*\(|\.(?:"
                               + "|".join(sorted(PATH_WRITES)) + r")\s*\(")
HARNESS_DIRECTORY = re.compile(r"(?:[\w./-]*/)?(?:\.claude|harness|tools)/?")
PATH_MUTATORS = PATH_WRITES | {"write_text", "write_bytes", "unlink", "rename"}
OS_MUTATORS = {"open", "remove", "unlink", "truncate", "mkdir", "makedirs", "rmdir", "removedirs", "chmod", "lchmod"}
TWO_PATH_OS_MUTATORS = {"rename", "renames", "replace"}
SHUTIL_TRANSFERS = {"copy", "copy2", "copyfile", "copytree", "copymode", "copystat"}


def read_mode(call, position):
    """Allow implicit and literal read modes, with no custom opener or unpacking."""
    if any(isinstance(arg, ast.Starred) for arg in call.args):
        return False
    if any(kw.arg not in {"mode", "buffering", "encoding", "errors", "newline"} for kw in call.keywords):
        return False
    modes = [kw.value for kw in call.keywords if kw.arg == "mode"]
    modes += call.args[position:position + 1]
    return not modes or (len(modes) == 1 and isinstance(modes[0], ast.Constant)
                         and modes[0].value in ("r", "rb", "rt"))


def literal_read_path(call):
    func = call.func
    if isinstance(func, ast.Name) and func.id == "open" and 1 <= len(call.args) <= 6 and read_mode(call, 1):
        return call.args[0]
    if isinstance(func, ast.Attribute):
        module = func.value
        if (isinstance(module, ast.Name) and module.id == "os" and func.attr in OS_READS
                or isinstance(module, ast.Attribute) and module.attr == "path"
                and isinstance(module.value, ast.Name) and module.value.id == "os" and func.attr in OS_PATH_READS):
            return call.args[0] if call.args else next((kw.value for kw in call.keywords if kw.arg == "path"), None)
    if not isinstance(func, ast.Attribute) or not is_path_constructor(func.value):
        return None
    path = func.value
    if len(path.args) == 1 and not path.keywords:
        if func.attr in PATH_READS or (func.attr == "open" and len(call.args) <= 5 and read_mode(call, 0)):
            return path.args[0]
    return None


def is_path_constructor(node):
    match node:
        case ast.Call(func=ast.Name(id="Path") | ast.Attribute(value=ast.Name(id="pathlib"), attr="Path")):
            return True
        case _:
            return False


def is_file_replace(receiver):
    return is_path_constructor(receiver) or isinstance(receiver, ast.Name) and receiver.id == "os"


def directory_base(path):
    """Return a protected directory used as the base of a path expression."""
    while True:
        match path:
            case ast.Constant(value=str() as value) if HARNESS_DIRECTORY.fullmatch(value):
                return value.rstrip("/")
            case ast.BinOp(left=base, op=ast.Add() | ast.Div()):
                path = base
            case ast.Call(args=[base, *_], func=(
                ast.Name(id="Path")
                | ast.Attribute(value=ast.Name(id="pathlib"), attr="Path")
                | ast.Attribute(value=ast.Attribute(value=ast.Name(id="os"), attr="path"), attr="join")
            )):
                path = base
            case _:
                return None


def write_operands(call):
    func = call.func
    if isinstance(func, ast.Name) and func.id == "open":
        if read_mode(call, 1):
            return []
        return call.args[:1] or [kw.value for kw in call.keywords if kw.arg == "file"]
    if not isinstance(func, ast.Attribute):
        return []
    receiver = func.value
    if isinstance(receiver, ast.Name):
        if receiver.id == "shutil":
            if func.attr == "unpack_archive":
                return call.args[1:2] + [kw.value for kw in call.keywords if kw.arg == "extract_dir"]
            if func.attr in {"chown", "make_archive"}:
                keyword = "path" if func.attr == "chown" else "base_name"
                return call.args[:1] + [kw.value for kw in call.keywords if kw.arg == keyword]
        if receiver.id == "shutil" and func.attr in SHUTIL_TRANSFERS:
            return call.args[1:2] + [kw.value for kw in call.keywords if kw.arg == "dst"]
        if receiver.id == "os" and func.attr in {"symlink", "link"}:
            return call.args[1:2] + [kw.value for kw in call.keywords if kw.arg == "dst"]
        if (receiver.id == "shutil" and func.attr in {"move", "rmtree"}
                or receiver.id == "os" and func.attr in OS_MUTATORS | TWO_PATH_OS_MUTATORS):
            count = 2 if func.attr in TWO_PATH_OS_MUTATORS | {"move"} else 1
            return call.args[:count] + [kw.value for kw in call.keywords if kw.arg in {"src", "dst", "path"}]
    if func.attr == "replace" and not is_file_replace(receiver):
        return []
    if func.attr in {"rename", "replace"}:
        return [receiver, *call.args[:1]]
    if func.attr == "open" and read_mode(call, 0):
        return []
    if func.attr in PATH_MUTATORS | {"open"}:
        return [receiver]
    return []


def mask_python_reads(source, legacy_write):
    """Mask literal reads and collect Python write operands and their protected directory bases."""
    try:
        tree = ast.parse(source)
    except (SyntaxError, ValueError, RecursionError):
        return (source if legacy_write else ""), [], []
    data = bytearray(source, "utf-8")
    offsets = [0, *(m.end() for m in re.finditer(rb"\r\n?|\n", data))]
    paths = []
    directories = []
    for call in ast.walk(tree):
        if not isinstance(call, ast.Call):
            continue
        path = literal_read_path(call)
        if isinstance(path, ast.Constant) and isinstance(path.value, str):
            start = offsets[path.lineno - 1] + path.col_offset
            end = offsets[path.end_lineno - 1] + path.end_col_offset
            data[start:end] = b" " * (end - start)
        else:
            for operand in write_operands(call):
                directory = directory_base(operand)
                if directory:
                    directories.append(directory)
                elif not legacy_write:
                    segment = ast.get_source_segment(source, operand)
                    if segment is not None:
                        paths.extend(word.rstrip("/") or "/" for word in re.findall(r"[\w./-]+", segment))
    return (data.decode("utf-8") if legacy_write else ""), paths, directories


def python_only_reads(source):
    """Whether nothing in the source looks like a write once its read-only open() calls are set aside."""
    try:
        tree = ast.parse(source)
    except (SyntaxError, ValueError, RecursionError):
        return False
    data = bytearray(source, "utf-8")
    offsets = [0, *(m.end() for m in re.finditer(rb"\r\n?|\n", data))]
    for call in ast.walk(tree):
        if (isinstance(call, ast.Call) and isinstance(call.func, ast.Name) and call.func.id == "open"
                and call.args and read_mode(call, 1)):
            start = offsets[call.func.lineno - 1] + call.func.col_offset
            data[start:start + 4] = b"    "
    source = data.decode("utf-8")
    return not INLINE_WRITES.search(source) and not PYTHON_FILE_CALLS.search(source)


def inline_writes(prog, args, harness_rule):
    if harness_rule and prog == "time":
        try:
            _, command = getopt.getopt(args, "af:o:pvqV", ["append", "format=", "output=", "portability",
                                                          "verbose", "quiet", "version", "help"])
        except getopt.GetoptError:
            return [], []
        start, prog = program(command)
        args = command[start + 1:]
    if prog not in {"python", "python3", "node", "perl", "ruby"}:
        return [], []
    paths = []
    directories = []
    for flag, source in zip(args, args[1:]):
        if flag not in {"-c", "-e"}:
            continue
        python = harness_rule and prog in {"python", "python3"} and flag == "-c"
        legacy_write = bool(INLINE_WRITES.search(source))
        if legacy_write or (python and PYTHON_FILE_CALLS.search(source)):
            if python:
                source, operands, directory_operands = mask_python_reads(source, legacy_write)
                paths.extend(operands)
                directories.extend(directory_operands)
            words = re.findall(r"[\w./-]+", source)
            if python:
                words = [word.rstrip("/") or "/" for word in words]
            paths.extend(words)
    return paths, directories


def paths_written(words, start, cwd, deleting_counts, harness_rule=False):
    """Return candidate write paths and protected directory bases from Python write operands."""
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
        if a == "-o" and prog in {"find", "grep", "egrep", "fgrep", "rg", "ag"}:
            continue  # find's "or" and grep's "only the match", not an output file
        if a in {"-o", "-O", "--output", "--out", "--output-document"}:
            out.append(args[i + 1])
    out += [a.split("=", 1)[1] for a in args if re.match(r"^--(output|out|output-document)=.", a)]
    inline_paths, directories = inline_writes(prog, args, harness_rule)
    return ([os.path.join(cwd, p) for p in out + inline_paths],
            [os.path.join(cwd, p) for p in directories])


def planner_may_write(path):
    """Check the resolved path and reject worktree copies of planner files."""
    return (os.path.realpath(os.path.dirname(path)) == ROOT
            and os.path.basename(path) in PLANNER_WRITES
            and os.path.dirname(os.path.realpath(path)) == ROOT
            and rel(path, ROOT) in PLANNER_WRITES)


def check_bash_writes(words, start, cwd, role, write_rules):
    if role == PLANNER:
        command = words
        if start < len(words) and os.path.basename(words[start]) in {"python", "python3"}:
            command = [word for i, word in enumerate(words)
                       if not (i > start and words[i - 1] == "-c" and python_only_reads(word))]
        paths, _ = paths_written(command, start, cwd, True)
        for path in paths:
            if rel(path, cwd) not in PLANNER_DISCARD and not planner_may_write(path):
                deny(PLANNER_MESSAGE)
    for deleting_counts, pattern, message in write_rules:
        if pattern is None:
            continue
        paths, directories = paths_written(words, start, cwd, deleting_counts,
                                           harness_rule=pattern in (HARNESS_PROTECTED, BACKLOG_PATH))
        for path, suffix in [(p, "") for p in paths] + [(p, "/") for p in directories]:
            r = rel(path, cwd)
            subject = r + suffix
            if pattern is BACKLOG_PATH and is_backlog(path, cwd):
                deny(message)
            if pattern is RULES_PROTECTED and role == PLANNER and planner_may_write(path):
                continue
            if not os.path.isabs(r) and pattern.search(subject) and not (pattern is HARNESS_PROTECTED and slug_of(path, cwd).startswith("harness_")):
                if pattern is GOLDEN_PATH:
                    deny(f"{message} To read a golden's records in a script, pipe the file to one that "
                         f"reads standard input and names no file: {GOLDEN_READ_FORM}", journal_message=message)
                if pattern is RECORDING_PATH:
                    deny_with_form(message, json_read(RECORDING))
                deny(message)


# ---------------------------------------------------------------- shell writes into the root checkout

# Options whose value is a word of its own and no file the program writes.
VALUE_OPTIONS = {"chmod": set(), "chown": set(), "mkdir": {"-m", "--mode"}, "shred": {"-n", "-s", "--iterations", "--size"},
                 "touch": {"-d", "-r", "-t", "--date", "--reference"}, "truncate": {"-r", "-s", "--reference", "--size"},
                 "install": {"-g", "-m", "-o", "--group", "--mode", "--owner"}}
OUTPUT_FILE_OPTION = {"curl": r"-[a-zA-Z]*o|--output", "wget": r"-[a-zA-Z]*O|--output-document",
                      **dict.fromkeys(["sort", "tree", "cc", "gcc", "g++", "clang", "clang++", "swiftc", "ld", "pandoc"],
                                      "-o|--output")}
# What a downloader without an output file writes into, the current directory unless an option names one.
DOWNLOAD_DIRECTORY_OPTION = {"curl": "--output-dir", "wget": r"-[a-zA-Z]*P|--directory-prefix"}
SOURCE_FLAGS = {"sed": r"-[nEr]*e|--expression", "node": r"-[ep]|-pe|--eval|--print"}
XARGS_VALUE_OPTIONS = {"-I", "-n", "-P", "-L", "-d", "-E", "-s", "-a", "--max-args", "--max-procs", "--max-lines",
                       "--delimiter", "--eof", "--max-chars", "--arg-file"}
OPENING_MODULES = {"io", "codecs", "gzip", "bz2", "lzma", "tarfile"}
# What node, Perl or Ruby source holds when it changes a file; printing and reading hold none of it.
HEREDOC = re.compile(r"""'[^']*'|"(?:[^"\\]|\\.)*"|\\.|(?<![<])<<(?!<)(-?)\s*([^\s;&|()<>]+)""")
SCRIPT_WRITES = re.compile(r"writeFile|appendFile|createWriteStream|unlink|rmSync|rmdir|rename|copyFile|truncate|mkdir|"
                           r"FileUtils|File\.(?:write|delete)|\bopen\b[^;]*['\"]\s*(?:>|\+<|[wa]b?\+?['\"])")


def neutralize(text):
    """The text with the <, >, & and | of arithmetic and of [[ ]] replaced, where they compare and
    combine and neither redirect nor separate, and the < of comments. Its length is kept."""
    out, i, quoted = list(text), 0, False

    def blank(start, end, characters):
        j, inner = start, False
        while j < end:
            if text[j] == "\\":
                j += 2
                continue
            if text[j] == "'" and not inner:
                k = text.find("'", j + 1)
                j = end if k < 0 else k + 1
                continue
            if text[j] == '"':
                inner = not inner
            elif text.startswith("$(", j) and not text.startswith("$((", j):
                j = closing(text, j + 2) + 1
                continue
            elif text[j] in characters:
                out[j] = "="
            j += 1

    while i < len(text):
        c = text[i]
        before = text[i - 1] if i else "\n"
        if c == "\\":
            i += 2
            continue
        if c == "'" and not quoted:
            j = text.find("'", i + 1)
            i = len(text) if j < 0 else j + 1
            continue
        if c == "#" and not quoted and before in " \t\n;&|(":
            j = text.find("\n", i)
            j = len(text) if j < 0 else j
            out[i:j] = text[i:j].replace("<", "=")
            i = j
            continue
        if c == '"':
            quoted = not quoted
        elif text.startswith("$((", i) or not quoted and before != "$" and text.startswith("((", i):
            start = i + (3 if c == "$" else 2)
            end = closing(text, start)
            loop = text[:i].rstrip().endswith("for")
            if text.startswith("))", end) and (c == "$" or loop or not re.search(r"[;\n]", text[start:end])):
                blank(start, end, "<>&|")
                i = end + 2
                continue
        elif not quoted and before in " \t\n;&|(!" and re.match(r"\[\[\s", text[i:]):
            end = re.compile(r"""(?:'[^']*'|"(?:[^"\\]|\\.)*"|\\.|(?!\]\])[^'"\\])*\]\]""", re.DOTALL).match(text, i + 2)
            if end:
                blank(i + 2, end.end() - 2, "<>&|")
                i = end.end()
                continue
        i += 1
    return "".join(out)


def mark_heredocs(command, sources):
    """The command without the bodies of its here-documents: each delimiter is replaced by a marker
    under which sources holds the body."""
    out, lines, i = [], command.split("\n"), 0
    while i < len(lines):
        line, bodies, pieces, end = lines[i], [], [], 0
        i += 1
        for match in HEREDOC.finditer(neutralize(line)):
            if match.group(2) is None:
                continue
            word = line[match.start(2):match.end(2)]
            delimiter = re.sub(r"[\\'\"]", "", word)
            body = []
            while i < len(lines) and (lines[i].lstrip("\t") if match.group(1) else lines[i]) != delimiter:
                body.append(lines[i].lstrip("\t") if match.group(1) else lines[i])
                i += 1
            i += 1
            marker = "nashi-heredoc-%d" % len(sources)
            sources[marker] = "\n".join(body)
            pieces += [line[end:match.start()], "<< " + marker]
            end = match.end()
            if delimiter == word:
                bodies += substitutions(sources[marker], quotes=False)
        out += ["".join(pieces) + line[end:], *bodies]
    return "\n".join(out)


def split_redirections(words, sources):
    """(the other words, the files the redirections write, the text fed to standard input or None)
    of one simple command, comments dropped."""
    rest, targets, stdin, i = [], [], None, 0
    while i < len(words):
        word = words[i]
        if word.startswith("#") and not isinstance(word, Quoted):
            break
        if isinstance(word, Quoted) or not redirection(word):
            rest.append(word)
            i += 1
            continue
        if rest and rest[-1].isdigit():
            rest.pop()
        target = words[i + 1] if i + 1 < len(words) else None
        attached = re.search(r"&(\d+-?|-)$", word)
        if word == "<<<":
            stdin = target
        elif word == "<<":
            stdin = sources.get(target)
        elif ">" in word and not attached and target is not None and not (word.endswith("&") and re.match(r"^(\d+-?|-)$", target)):
            targets.append(target)
        i += 1 if attached else 2
    return rest, targets, stdin


def python_targets(source):
    """Files that Python source writes; None stands for one that is not written out."""
    try:
        tree = ast.parse(source)
    except (SyntaxError, ValueError, RecursionError):
        return [None] if INLINE_WRITES.search(source) else []
    targets = []
    for call in ast.walk(tree):
        if not isinstance(call, ast.Call):
            continue
        match call.func:
            case ast.Attribute(value=ast.Name(id=module), attr="open") if module in OPENING_MODULES:
                operands = [] if read_mode(call, 1) else call.args[:1]
            case _:
                operands = write_operands(call)
        for operand in operands:
            if is_path_constructor(operand) and len(operand.args) == 1:
                operand = operand.args[0]
            literal = isinstance(operand, ast.Constant) and isinstance(operand.value, str)
            targets.append(operand.value if literal else None)
    return targets


def option_values(args, names):
    """(the values of the options that match names, the other arguments)."""
    values, rest, i = [], [], 0
    while i < len(args):
        name, equals, value = args[i].partition("=")
        if args[i].startswith("-") and re.fullmatch(names, name):
            if equals and name.startswith("--"):
                values.append(value)
            elif i + 1 < len(args):
                values.append(args[i + 1])
                i += 1
        else:
            rest.append(args[i])
        i += 1
    return values, rest


def is_interpreter(prog):
    return prog in {"node", "perl", "ruby"} or bool(re.fullmatch(r"python(3(\.\d+)?)?", prog))


def source_flag(prog):
    """The words after which an interpreter or sed takes its source."""
    if prog.startswith("python"):
        return r"-[a-zA-Z]*c"
    return SOURCE_FLAGS.get(prog, r"-(?![MImr])[a-zA-Z0-9]*[eE]")


def reads_script_from_stdin(prog, args):
    values = {"-W", "-X"} if prog.startswith("python") else {"-I", "-r"}
    for i, arg in enumerate(args):
        if re.fullmatch(source_flag(prog), arg) or prog.startswith("python") and arg == "-m":
            return False
        if arg == "-":
            return True
        if not arg.startswith("-") and not (i and args[i - 1] in values):
            return False
    return True


def source_targets(prog, source):
    """Files that the source an interpreter runs writes; None stands for one it does not name."""
    if prog.startswith("python"):
        return python_targets(source)
    return [None] if SCRIPT_WRITES.search(source) else []


def argument_targets(prog, args):
    """Files that a program writes, deletes or moves, as far as its arguments say; None stands for
    one that they do not name."""
    targets = []
    if any(a in {"--help", "--version"} for a in args):
        return targets
    if is_interpreter(prog) or prog == "sed":
        flag = source_flag(prog)
        marked = {i + 1 for i, a in enumerate(args[:-1]) if re.fullmatch(flag, a)}
        in_place = any(re.match(r"^-(?![MImr])[a-zA-Z0-9]*i|^--in-place", a) for a in args)
        sources = [args[i] for i in sorted(marked)]
        args = [a for i, a in enumerate(args) if i not in marked]
        if prog != "sed":
            targets += [t for source in sources for t in source_targets(prog, source)]
        if in_place and prog in {"sed", "perl", "ruby"}:
            files = [a for a in args if not a.startswith("-")]
            targets += files[1:] if prog == "sed" and not sources and "-f" not in args else files
    directory, args = option_values(args, r"-t|--target-directory") if prog in {"cp", "mv", "install", "ln"} else ([], args)
    operands = args
    if names := VALUE_OPTIONS.get(prog):
        operands = option_values(args, "|".join(map(re.escape, names)))[1]
    positional = [a for a in operands if not a.startswith("-")]
    if prog in {"chmod", "chown"} and not any(re.match(r"^(-[rwxXst]+$|--reference=)", a) for a in args):
        positional = positional[1:]
    if prog == "patch":
        if "--dry-run" not in args:
            directory, rest = option_values(args, r"-d|--directory")
            _, rest = option_values(rest, r"-i|--input|-p|--strip")
            files = [a for a in rest if not a.startswith("-")]
            targets += directory or files[:1] or ["."]
    elif prog in MODIFY_ALL_ARGS | {"mkdir", "rmdir"}:
        targets += positional + directory
    elif prog in MODIFY_LAST_ARG:
        if directory:
            targets += directory
        elif prog == "ln" and len(positional) == 1:
            targets.append(os.path.basename(positional[0]))
        else:
            targets += positional[-1:]
    if prog == "dd":
        targets += [a[3:] for a in args if a.startswith("of=")]
    if prog in OUTPUT_FILE_OPTION:
        written = option_values(args, OUTPUT_FILE_OPTION[prog])[0]
        files = [t for t in written if t != "-"]
        if prog in DOWNLOAD_DIRECTORY_OPTION:
            into = option_values(args, DOWNLOAD_DIRECTORY_OPTION[prog])[0]
            if prog == "curl":
                files = [os.path.join(into[-1], t) for t in files] if into else files
                current = any(re.match(r"^-[a-zA-Z]*O|^--remote-name", a) for a in args)
            else:
                current = not written and not any(a == "--spider" or "O-" in a or a == "-V" for a in args)
            if current:
                files += into[-1:] or ["."]
        targets += files
    if prog == "tar":
        mode = "".join(a for i, a in enumerate(args) if re.match(r"^-[a-zA-Z]", a) or not i and not a.startswith("-"))
        if "x" in mode or "--extract" in args:
            if "O" not in mode and "--to-stdout" not in args:
                targets += option_values(args, r"-C|--directory")[0] or ["."]
        elif "c" in mode or "--create" in args:
            old_style = args[1:2] if args and not args[0].startswith("-") and "f" in args[0] else []
            targets += [t for t in option_values(args, r"-[a-zA-Z]*f|--file")[0] + old_style if t != "-"]
    if prog == "unzip" and not any(re.match(r"^-[a-zA-Z]*[lptvZz]", a) for a in args):
        targets += option_values(args, "-d")[0] or ["."]
    if prog == "find":
        end = next((i for i, a in enumerate(args) if a.startswith("-") or a in {"(", "!"}), len(args))
        starts = args[:end] or ["."]
        if "-delete" in args:
            targets += starts
        for i, action in enumerate(args):
            if action in {"-exec", "-execdir", "-ok", "-okdir"}:
                command = find_command(args[i + 1:])
                for start in starts:
                    changes, written = shell_targets([w.replace("{}", start) for w in command])
                    targets += [None if t is None else os.path.join(*changes, t) for t in written]
        targets += option_values(args, r"-fprint0?|-fls")[0]
    return targets


def find_command(words):
    """The command of a find action: the words up to `;` or `+`."""
    return words[:next((i for i, w in enumerate(words) if w in {";", "+"}), len(words))]


def xargs_targets(args):
    """(directory changes, files written) of the command xargs runs; what it takes from its standard
    input is unnamed."""
    i, placeholder = 0, None
    while i < len(args) and args[i].startswith("-"):
        option = args[i]
        if option == "-I":
            placeholder = args[i + 1] if i + 1 < len(args) else None
        elif option.startswith("-I"):
            placeholder = option[2:]
        elif option.startswith(("-i", "--replace")):
            placeholder = option.partition("=")[2] or (option[2:] if option.startswith("-i") else "") or "{}"
        i += 2 if option in XARGS_VALUE_OPTIONS else 1
    command = args[i:]
    _, prog = program(command)
    changes, targets = shell_targets(command)
    if placeholder:
        targets = [None if t and placeholder in t else t for t in targets]
    elif prog in (MODIFY_ALL_ARGS - {"tee", "patch"}) | {"mkdir", "rmdir"} or prog in {"sed", "perl", "ruby"} and any(
            re.match(r"^-[a-zA-Z0-9]*i|^--in-place", a) for a in command):
        targets.append(None)
    return changes, targets


def git_targets(args):
    changes = [args[i + 1] for i, a in enumerate(args[:-1]) if a == "-C"]
    verb, rest = git_subcommand(args)
    targets = option_values(rest, "--output")[0]
    if verb in {"checkout", "restore", "rm", "mv", "update-index"}:
        targets += [a for a in option_values(rest, r"-s|--source|-b|-B|--orphan")[1] if not a.startswith("-")]
    if verb == "apply" and ("--apply" in rest or not {"--check", "--stat", "--numstat", "--summary"} & set(rest)):
        targets.append(None)
    return changes, targets


def shell_targets(words):
    """(directory changes, files written) of the words of one simple command without redirections;
    None stands for an unnamed file."""
    start, prog = program(words)
    for i, word in enumerate(words[:start + 1]):
        if os.path.basename(word) == "xargs":
            return xargs_targets(words[i + 1:])
    args = words[start + 1:]
    if prog == "time":
        try:
            _, command = getopt.getopt(args, "af:o:pvqV", ["append", "format=", "output=", "portability", "verbose", "quiet"])
        except getopt.GetoptError:
            command = []
        return shell_targets(command)
    if prog == "git":
        return git_targets(args)
    return [], argument_targets(prog, args) if prog else []


def in_root_checkout(path):
    """Whether the absolute path lies in the root checkout outside the item's own worktree and the
    state of harness/long-run."""
    if path != ROOT and not path.startswith(ROOT + os.sep):
        return False
    parts = os.path.relpath(path, ROOT).split(os.sep)
    if parts[:2] == [".harness", "long-run"]:
        return False
    if parts[0] != ".worktrees" or len(parts) < 2:
        return True
    own = os.environ.get("NASHI_ITEM", "").replace("/", "_")
    return bool(own) and parts[1] != own and os.path.exists(os.path.join(ROOT, ".worktrees", own, ".git"))


def root_places(path):
    """The places in the root checkout that writing, deleting or moving path would change: what it
    resolves to, and its own directory entry."""
    parent, name = os.path.split(path.rstrip("/") or "/")
    places = [os.path.realpath(path)]
    if name not in {"", ".", ".."}:
        places.append(os.path.join(os.path.realpath(parent), name))
    return [p for p in places if in_root_checkout(p)]


def check_root_targets(targets, cwd, role):
    """Denies a write of one of targets from the directory cwd that reaches the root checkout."""
    from_root = in_root_checkout(os.path.realpath(cwd))
    for target in targets:
        if target is not None:
            target = os.path.expanduser(target)
        expansion = re.search(r"[$`]", target) if target is not None else None
        if target is None or expansion or not os.path.isabs(target) and re.search(r"[$`]", cwd):
            # What is written out before the first expansion may already name the place.
            prefix = os.path.dirname(target[:expansion.start()]) if expansion else ""
            if os.path.isabs(prefix):
                real = os.path.realpath(prefix)
                if root_places(prefix):
                    deny(REVIEWER_MESSAGE if role == REVIEWER else WORKER_WRITE_MESSAGE)
                if not ROOT.startswith(real.rstrip("/") + "/"):
                    continue
            if from_root:
                deny(UNREADABLE_TARGET_MESSAGE)
            continue
        for place in root_places(os.path.join(cwd, target)):
            if role == REVIEWER and REVIEW_FINDINGS.match(os.path.relpath(place, ROOT)):
                continue
            message = REVIEWER_MESSAGE if role == REVIEWER else WORKER_WRITE_MESSAGE
            if os.path.relpath(place, ROOT).startswith("oracle/results/"):
                deny_with_form(message, json_read(os.path.join(ROOT, ORACLE)))
            deny(message)


def check_root_shell(command, cwd, role, depth=0):
    """Denies the roles that check_write keeps out of the root checkout a shell write into it."""
    if role in PRIVILEGED_ROLES or role == PLANNER:
        return
    sources = {}
    text = neutralize(mark_heredocs(command, sources))
    scope_cwds, carried = {(): cwd}, None
    for words, scope, executable, piped in simple_commands(text):
        if not executable:
            continue
        for level in range(1, len(scope) + 1):
            scope_cwds.setdefault(scope[:level], scope_cwds[scope[:level - 1]])
        here = scope_cwds[scope]
        words, redirected, stdin = split_redirections(words, sources)
        check_root_targets(redirected, here, role)
        if stdin is None and piped:
            stdin = carried
        start, prog = program(words)
        carried = stdin if prog in {"cat", "tee"} else None
        args = words[start + 1:]
        if prog == "cd":
            scope_cwds[scope] = os.path.normpath(os.path.join(here, cd_target(args)))
            continue
        changes, targets = shell_targets(words)
        directory = os.path.join(here, *map(os.path.expanduser, changes))
        check_root_targets(targets, directory, role)
        if stdin is not None:
            if prog in SHELLS - {"eval"} and depth < 4:
                operand, _ = shell_operand(words, start)
                if "-s" in args or operand >= len(words) or words[operand] == "/dev/stdin":
                    check_root_shell(stdin, here, role, depth + 1)
            elif is_interpreter(prog) and reads_script_from_stdin(prog, args):
                check_root_targets(source_targets(prog, stdin), here, role)
        if prog == "find" and depth < 4:
            for i, action in enumerate(args):
                if action in {"-exec", "-execdir", "-ok", "-okdir"}:
                    inner = find_command(args[i + 1:])
                    inner_start, inner_prog = program(inner)
                    if inner_prog in SHELLS:
                        operand, is_command = shell_operand(inner, inner_start)
                        if is_command and operand < len(inner):
                            check_root_shell(inner[operand], here, role, depth + 1)


def check_long_run(words, start, cwd):
    word = os.path.expanduser(words[start])
    if "/" in word:
        path = os.path.join(cwd, word)
    elif word == "long-run":
        env = dict(os.environ)
        for prefix in words[:start]:
            if prefix.startswith("PATH="):
                env["PATH"] = prefix[5:]
        search = os.pathsep.join(os.path.join(cwd, d) for d in os.get_exec_path(env))
        path = shutil.which(word, path=search)
        if path is None:
            return
    else:
        return
    real = os.path.realpath(path)
    parent = os.path.realpath(os.path.dirname(path))
    root_script = os.path.join(ROOT, "harness", "long-run")
    named_launcher = os.path.basename(path) == "long-run" and "harness" in {
        os.path.basename(os.path.dirname(os.path.normpath(path))), os.path.basename(parent),
    }
    resolved_launcher = os.path.basename(real) == "long-run" and os.path.basename(os.path.dirname(real)) == "harness"
    if (named_launcher or resolved_launcher) and (
        real != root_script or (named_launcher and parent != os.path.dirname(root_script))
    ):
        replacement = shlex.join([root_script, *words[start + 1:]])
        message = "workers use the root checkout's long-run (ADR-0160)."
        deny(message + " Run this in the item worktree: " + replacement, journal_message=message)


def cd_target(args, *, default="~"):
    """The directory named by cd, or the supplied default when it has no operand."""
    targets = [a for i, a in enumerate(args) if not redirection(a) and not (i and redirection(args[i - 1]) and not re.search(r"&\d$", args[i - 1]))]
    targets = [a for a in targets if a not in {"-L", "-P", "-e", "-@", "--"}]
    target = targets[-1] if targets else default
    return os.path.expanduser(target) if target is not None else None


def check_bash(event, role):
    inp = event.get("tool_input") or {}
    raw = inp.get("command") or ""
    if role not in PRIVILEGED_ROLES:
        timeout = inp.get("timeout")
        if inp.get("run_in_background") or (isinstance(timeout, (int, float)) and timeout > MAX_TIMEOUT_MS):
            if role in FABLE_ROLES:
                guidance = "Report the command and why you could not run it"
            else:
                guidance = "Use harness/long-run start, then harness/long-run wait until the command exits"
            deny(f"subagents run no command in the background and none with a timeout above {MAX_TIMEOUT_MS} ms: "
                 f"a context must not wait past its prompt cache. {guidance} (PROMPT.md §4).")
    cwd = event.get("cwd") or ROOT
    commands = simple_commands(strip_heredocs(raw))
    if roots := restricted_record_roots(role):
        check_transcript_commands(commands, cwd, roots)
    if "NASHI_REBASE_PATHS" in os.environ:
        check_rebase_bash(raw, os.path.abspath(cwd))
        return
    image_message = "image files must not be written into conformance/ or docs/ (PROMPT.md §7.8). Only conformance/fixtures/ may hold self-made test inputs."
    write_rules = [
        (False, IMAGE_PATH, image_message),
        (False, GOLDEN_PATH, GOLDEN_MESSAGE),
        (True, RECORDING_PATH, RECORDING_MESSAGE),
        (True, PROBE_PATH if is_implementer(role) else None, "implementers must not change probes; fix the implementation (PROMPT.md §2.3 item 3)."),
        (True, None if role in PRIVILEGED_ROLES else RULES_PROTECTED, RULES_MESSAGE),
        (True, None if role in PRIVILEGED_ROLES else HARNESS_PROTECTED, HARNESS_MESSAGE),
        (True, None if role in PRIVILEGED_ROLES or role == PLANNER else BACKLOG_PATH, BACKLOG_MESSAGE),
    ]
    scope_cwds = {(): cwd}
    for words, scope, executable, piped in commands:
        # Only the long-run rule uses shell-local directories. Keep the existing
        # conservative directory tracking for the other rules.
        for depth in range(1, len(scope) + 1):
            scope_cwds.setdefault(scope[:depth], scope_cwds[scope[:depth - 1]])
        command_cwd = scope_cwds[scope]
        start, prog = program(words)
        if not prog:
            # Only assignments and redirections: `> file` still truncates the file.
            check_bash_writes(words, len(words), cwd, role, write_rules)
            continue
        args = words[start + 1:]
        if prog == "cd":
            # Bash opens the redirections of cd before it changes directory; its target is no redirection.
            check_bash_writes(words, len(words), cwd, role, write_rules)
            target = cd_target(args)
            cwd = os.path.normpath(os.path.join(cwd, target))
            scope_cwds[scope] = os.path.normpath(os.path.join(command_cwd, target))
            if is_implementer(role) and HOLDOUT_PATH.search(rel(cwd, cwd) + "/"):
                deny("implementers must not enter the holdout (PROMPT.md §7.4).")
            continue
        if words[start].startswith("$") or words[start].startswith("`"):
            deny("the program of a command must be written out, not taken from a variable or substitution, so that it can be checked.")

        if role in LONG_RUN_ROLES and executable:
            check_long_run(words, start, command_cwd)
            if prog in SHELLS - {"eval", "source", "."}:
                operand, is_command = shell_operand(words, start)
                if operand < len(words) and not is_command:
                    check_long_run(words, operand, command_cwd)

        # -- prohibited programs, wherever they stand in the command (after find -exec, wrappers, ...)
        if prog == "git":
            check_git(args, role, cwd)
        if role == PLANNER and os.path.realpath(os.path.join(cwd, words[start])) == os.path.join(ROOT, "harness", "commit-main"):
            paths = args[:-2]
            if (os.path.realpath(cwd) != ROOT or args[-2:-1] != ["-m"] or not paths
                    or any(not planner_may_write(os.path.join(ROOT, path)) for path in paths)):
                deny(PLANNER_MESSAGE)
        scan = [] if prog == "git" or prog in INERT or (prog == "command" and "-v" in words) else range(start, len(words))
        for i in scan:
            base = os.path.basename(words[i])
            later = words[i + 1:]
            if base in REMOTE_TOOLS:
                deny("direct %s is prohibited; only the oracle daemon talks to the Mac. Queue work with harness/oracle-request (PROMPT.md §2.4)." % base)
            if base in XCODE_TOOLS:
                deny("Xcode tools run only on the Mac via the oracle daemon (PROMPT.md §2.4).")
            if base == "git" and i > start:
                check_git(later, role, cwd)
            if base in {"swift", "swift-build", "swift-test", "swift-run", "swift-package"}:
                verbs = {base[6:]} if "-" in base else {w for w in later if not w.startswith("-")}
                if verbs & {"build", "test", "run"} and role in FABLE_ROLES:
                    deny(FABLE_MESSAGE)
                if verbs & {"symbolgraph-extract", "api-digester"}:
                    deny("API extraction tools are prohibited (PROMPT.md §2.1 item 2).")
                if "publish" in verbs:
                    deny("publishing packages is prohibited (PROMPT.md §2.4).")
            if role in FABLE_ROLES and (base in FABLE_PROGRAMS or "/".join(os.path.normpath(words[i]).split("/")[-2:]) in FABLE_PROGRAMS):
                deny(FABLE_MESSAGE)
            if role not in PRIVILEGED_ROLES and "/".join(os.path.normpath(words[i]).split("/")[-2:]) in LOOP_PROGRAMS:
                deny(LOOP_MESSAGE)
            # By its spelling, since the directory may not be known; /dev is another thing.
            if (role not in PRIVILEGED_ROLES and base == "dev" and os.path.normpath(words[i]) != "/dev"
                    and ("/" in words[i] or i == start or prog in SHELLS)):
                deny(DEV_MESSAGE)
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
                    message = "implementers must not read or run the holdout (PROMPT.md §7.4)"
                    deny(f"{message}: the wildcard or brace in `{a}` is expanded in a directory that leads to it.",
                         journal_message=message + ": a wildcard or brace expands in a directory that leads to it.")
            if prog in SEARCHERS:
                recursive = prog in {"rg", "ag", "find", "tree", "tar", "zip", "du"} or any(re.match(r"^-[a-zA-Z]*[rR]", a) or a == "--recursive" for a in args)
                targets = positional[1:] if prog in {"rg", "ag", "grep", "egrep", "fgrep", "awk", "sed"} else positional
                if prog == "find":
                    targets = args[:next((i for i, a in enumerate(args) if a.startswith("-") or a in {"(", "!"}), len(args))]
                if prog in {"rg", "ag", "grep", "egrep", "fgrep"}:
                    # Read again without the values of options: a filter is no place to search, and
                    # a pattern given by an option leaves every positional argument a place.
                    flags, places = search_arguments(prog, args)
                    files = prog == "rg" and "--files" in flags
                    pattern_option = prog != "ag" and bool(flags & PATTERN_OPTIONS)
                    if not files and not pattern_option:
                        places = places[1:]
                    # Keep the working-directory default for ag and GNU recursive grep.
                    stdin_search = prog == "rg" and piped and start == 0 and not flags & {
                        "--files", "--type-list", "--generate", "--no-stdin", "--help", "-h", "--version", "-V",
                    }
                    if stdin_search and not places:
                        recursive = False
                    targets += [a for a in places if a not in targets]
                    if recursive and not places:
                        targets.append(".")
                    unexpanded = places
                else:
                    unexpanded = targets
                for a in targets or (["."] if recursive else []):
                    if a in {"*", "**"} or (a in unexpanded and pattern_reaches_holdout(a, cwd)) or exposes_holdout(rel(os.path.join(cwd, a), cwd)):
                        deny(f"implementers must scope file commands to {implementer_read_scope(cwd)}, "
                             "without a wildcard or brace that is expanded above them, so the holdout is not read (PROMPT.md §7.4).")


    check_root_shell(raw, event.get("cwd") or ROOT, role)


def check_write(event, role, path):
    base = event.get("cwd") or ROOT
    if path and (roots := restricted_record_roots(role)):
        check_transcript_path(path, base, roots)
    r = rel(path, base)
    if role not in PRIVILEGED_ROLES and role != PLANNER and is_backlog(path, base):
        deny(BACKLOG_MESSAGE)
    if "NASHI_REBASE_PATHS" in os.environ:
        check_owned_path(path, base)
        return
    if role == PLANNER:
        if not path or not planner_may_write(os.path.join(base, path)):
            deny(PLANNER_MESSAGE)
        return
    if role == REVIEWER:
        real = os.path.realpath(os.path.join(base, path)) if path else ""
        inside = real.startswith(ROOT + os.sep) and REVIEW_FINDINGS.match(os.path.relpath(real, ROOT))
        # Only in a worktree harness/item start made, so a mistyped slug makes no directory.
        worktree = inside and os.path.exists(os.path.join(ROOT, *os.path.relpath(real, ROOT).split("/")[:2], ".git"))
        if event.get("tool_name") != "Write" or not worktree:
            deny(REVIEWER_MESSAGE)
        return
    if os.path.isabs(r):
        return  # outside the repository
    if IMAGE_PATH.search(r):
        deny("image files must not be written into conformance/ or docs/ (PROMPT.md §7.8).")
    if GOLDEN_PATH.search(r):
        deny(GOLDEN_MESSAGE)
    if RECORDING_PATH.search(r):
        deny(RECORDING_MESSAGE)
    if is_implementer(role) and PROBE_PATH.search(r):
        deny("implementers must not change probes; fix the implementation (PROMPT.md §2.3 item 3).")
    if os.path.basename(r) == "AGENTS.md":
        deny("AGENTS.md must not be created (PROMPT.md §8.3).")
    if role in PRIVILEGED_ROLES:
        return
    if RULES_PROTECTED.search(r):
        deny(RULES_MESSAGE)
    if HARNESS_PROTECTED.search(r) and not slug_of(path, base).startswith("harness_"):
        deny(HARNESS_MESSAGE)
    if is_implementer(role) and HOLDOUT_PATH.search(r):
        deny("implementers must not touch the holdout (PROMPT.md §7.4).")
    if in_root_worktree(os.path.dirname(os.path.join(base, path))):
        deny(WORKER_WRITE_MESSAGE)


def check_read(event, role, path, recursive):
    base = event.get("cwd") or ROOT
    if roots := restricted_record_roots(role):
        check_transcript_path(path or ".", base, roots, recursive=recursive)
    if "NASHI_REBASE_PATHS" in os.environ:
        if recursive:
            deny("during a rebase resolution, read assigned files directly")
        check_owned_path(path, base, read=True)
        return
    if SDK_PATH.search(path or ""):
        deny("reading or searching the Apple SDK, Xcode, or simulator runtime is prohibited (PROMPT.md §2.1 item 2).")
    if is_implementer(role):
        r = rel(path, base) if path else rel(base, base)
        if HOLDOUT_PATH.search(r + "/"):
            deny("implementers must not read conformance/holdout/, its goldens, or the oracle's queue, which names holdout probes (PROMPT.md §7.4).")
        if recursive and exposes_holdout(r):
            deny(f"implementers must give searches a path scoped to {implementer_read_scope(base)} "
                 "so the holdout is not read (PROMPT.md §7.4).")


def command_names_holdout(command, cwd):
    if HOLDOUT_WORD.search(command):
        return True
    sensitive = re.compile(r"(^|/)(holdout|_holdout)(/|$)|(^|/)oracle/queue(/|$)")
    if sensitive.search(rel(".", cwd)):
        return True
    return any(sensitive.search(word) or sensitive.search(rel(word, cwd))
               for words, _, _, _ in simple_commands(command) for word in words
               if "/" in word or word in {"holdout", "_holdout"})


def rebase_read_hint(event, role, *, explicit_cd=False):
    inp = event.get("tool_input")
    cwd = event.get("cwd") or ROOT
    if not isinstance(inp, dict) or not isinstance(cwd, str):
        return ""
    cwd = os.path.abspath(cwd)
    worktree = rebase_worktree()
    if event.get("tool_name") == "Bash":
        raw = inp.get("command")
        if not isinstance(raw, str):
            return ""
        words = lex(raw.strip()) or []
        candidates = [parts[0] for word in words if (parts := shlex.split(word))]
    else:
        candidates = [inp.get("file_path") or inp.get("notebook_path")]
        if not isinstance(candidates[0], str):
            return ""
    assigned = set(json.loads(os.environ["NASHI_REBASE_PATHS"]))
    for candidate in candidates:
        if re.match(r":[123]:", candidate):
            candidate = candidate[3:]
        for base in (cwd, worktree):
            path = os.path.relpath(os.path.join(base, candidate), worktree)
            if path not in assigned:
                continue
            prefix = "" if cwd == worktree and not explicit_cd else shlex.join(["cd", "--", worktree]) + " && "
            for args in (["cat", "--", "./" + path], ["sed", "-n", "1,80p", "./" + path],
                         ["git", "status", "--short", "--", "./" + path]):
                command = prefix + shlex.join(args)
                try:
                    check_bash(dict(event, tool_input={"command": command}), role)
                except Rejection:
                    continue
                return " To inspect the assigned path, run: " + command
    return ""


# Keep only recognized program names and standalone flags. An argument may
# be a bare probe identifier, including in an unknown or attached option.
JOURNAL_OPTIONS = {
    option for options in (*REBASE_GIT_OPTIONS.values(), *REBASE_FILE_OPTIONS.values())
    for option in options if option.startswith("-")
} | {"-F", "-A", "-B", "-C", "-E", "-nE", "-nF", "-i", "-w", "-r", "-R", "-f", "-q",
     "--fixed-strings", "--after-context", "--before-context", "--context",
     "--force", "--no-optional-locks", "--literal-pathspecs", "--no-pager"}
JOURNAL_PROGRAMS = set(REBASE_FILE_OPTIONS) | {
    "cd", "git", "grep", "rg", "sed", "ls", "find", "python3", "bash", "sh", "make",
}


def command_shape(command, tool):
    if not isinstance(command, str):
        return tool
    shapes = []
    for words, _, executable, _ in simple_commands(command):
        if not words or not executable:
            continue
        program, *args = words
        program = os.path.basename(program)
        if program not in JOURNAL_PROGRAMS:
            shapes.append("(other program)")
            continue
        options = args[:args.index("--")] if "--" in args else args
        shapes.append(" ".join([program, *(arg for arg in options if arg in JOURNAL_OPTIONS)]))
    return " | ".join(shapes) or tool


def record_rejection(event, role, message, *, omit_command=False, form=False):
    if not os.environ.get("NASHI_AGENT_SESSION"):
        return
    try:
        from dispatch_journal import append_event
        tool = event.get("tool_name")
        if not isinstance(tool, str) or not tool:
            tool = "(unknown tool)"
        fields = dict(role=role, item=os.environ.get("NASHI_ITEM"), tool=tool, message=message)
        if form:
            fields["form"] = True  # harness/dispatch-journal.md
        session = event.get("session_id")
        if isinstance(session, str) and session:
            fields["session"] = session
        if fields["item"] and (run_id := os.environ.get("NASHI_DISPATCH_RUN_ID")):
            fields["run_id"] = run_id
        if role == "implementer" and (step_id := os.environ.get("NASHI_WORK_STEP_ID")):
            fields["step_id"] = step_id
        inp = event.get("tool_input")
        command = inp.get("command") if tool == "Bash" and isinstance(inp, dict) else None
        # A command can name a probe without naming its path.
        full_command = role == os.environ.get("NASHI_ROLE") == "implementer"
        if full_command and not omit_command and "§7.4" not in message and "holdout" not in message.casefold():
            cwd = event.get("cwd")
            cwd = cwd if isinstance(cwd, str) and cwd else ROOT
            if not isinstance(command, str) or not command_names_holdout(command, cwd):
                fields["command"] = command if isinstance(command, str) else tool
        if not full_command:
            fields["command_shape"] = command_shape(command, tool)
        state = os.environ.get("NASHI_STATE_DIR") or os.path.join(ROOT, "harness", "state")
        append_event(os.path.join(state, "dispatch"), "worker-hook-rejection", **fields)
    except Exception as error:
        sys.stderr.write(f"pretool: cannot record hook rejection ({type(error).__name__})\n")


def command_form_hint(reason, role, directory):
    if reason == TRANSCRIPT_MESSAGE:
        return " " + REPLAY_OUTPUT
    if reason.startswith("the program of a command must be written out"):
        form = LITERAL_PROGRAM
    elif match := re.match(r"implementers must give git (show|diff|grep|log) explicit pathspecs", reason):
        form = read_form(role, directory, match[1])
    elif reason.startswith(("implementers must scope file commands", "implementers must give searches")):
        form = read_form(role, directory, "search")
    else:
        return ""
    return f" Example: `{form}`."


def main():
    event = {}
    role = os.environ.get("NASHI_ROLE", "")
    try:
        try:
            payload = json.load(sys.stdin)
            if not isinstance(payload, dict):
                raise ValueError
        except ValueError:
            deny("hook input was not valid JSON; failing closed.")
        event = payload
        caller = role_of(event)
        role = caller or role
        check_tool(event, caller)
    except Rejection as error:
        directory = event.get("cwd")
        hint = command_form_hint(str(error), role, directory if isinstance(directory, str) else ROOT)
        if "NASHI_REBASE_PATHS" in os.environ and str(error).startswith("during a rebase resolution"):
            try:
                hint = rebase_read_hint(event, role, explicit_cd=os.environ.get("NASHI_CODEX_EXPLICIT_CD") == "1")
            except Exception as hint_error:  # A diagnostic cannot change the refusal verdict.
                sys.stderr.write(f"pretool: cannot suggest a rebase command ({type(hint_error).__name__})\n")
        sys.stderr.write(f"REJECTED by .claude/hooks/pretool.py: {error}{hint}\n")
        record_rejection(event, role, error.journal_message)
        sys.exit(2)
    except Exception as error:  # a bug in the hook must not open the gate
        sys.stderr.write("REJECTED by .claude/hooks/pretool.py: the hook failed (%s: %s); failing closed.\n" % (type(error).__name__, error))
        record_rejection(event, role, "the hook failed; failing closed.")
        sys.exit(2)


def check_tool(event, role):
    tool = event.get("tool_name") or ""
    inp = event.get("tool_input") or {}
    if "NASHI_REBASE_PATHS" in os.environ and tool not in {
        "Bash", "Read", "Edit", "Write", "MultiEdit", "NotebookEdit", "StructuredOutput",
    }:
        deny("during a rebase resolution, use only tools scoped to the assigned paths")
    if tool == "Bash":
        check_bash(event, role)
    elif tool == "Monitor" and transcripts_restricted(role):
        deny("Monitor is unavailable to roles with restricted transcript access (ADR-0195).")
    elif tool == "Monitor":
        check_transcript_commands(simple_commands(strip_heredocs(inp.get("command") or "")),
                                  event.get("cwd") or ROOT, restricted_record_roots(role))
    elif tool in {"Write", "Edit", "MultiEdit"}:
        check_write(event, role, inp.get("file_path") or "")
    elif tool == "NotebookEdit":
        check_write(event, role, inp.get("notebook_path") or "")
    elif role == PLANNER and tool in {"Task", "Agent"}:
        deny("the planner launches no agent; the dispatcher starts queued items (PROMPT.md §4).")
    elif tool == "Read":
        check_read(event, role, inp.get("file_path") or "", False)
    elif tool in {"Grep", "Glob"}:
        path = inp.get("path") or ""
        pattern = (inp.get("glob") or "") + " " + ((inp.get("pattern") or "") if tool == "Glob" else "")
        if roots := restricted_record_roots(role):
            base = os.path.join(event.get("cwd") or ROOT, path)
            for glob in (inp.get("glob"), inp.get("pattern") if tool == "Glob" else None):
                if glob:
                    check_transcript_path(glob, base, roots, pattern=True)
        check_read(event, role, path, True)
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
    main()
