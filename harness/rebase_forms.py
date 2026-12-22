# SPDX-License-Identifier: Apache-2.0
"""The command forms of a rebase resolution, shared by the hook's rule and the flow's task text."""
import re
import shlex

REBASE_FIXED_OPTIONS = ("-F", "--fixed-strings")
REBASE_CONTEXT_OPTIONS = ("-A", "-B", "-C", "--after-context", "--before-context", "--context")
# What the flow's rebase task shows its worker: one example of each form the hook's rules admit.
REBASE_SEARCH_EXAMPLES = (
    "grep -n '^<<<<<<<' {path}", "rg -n '^(<<<<<<<|=======|>>>>>>>)' {path}",
    "rg -n -F '<<<<<<<' {path}", "grep -n -A 2 '<<<<<<<' {path}",
    "rg -n -B 2 '=======' {path}", "rg -n -C 2 '>>>>>>>' {path}", "sed -n 638,647p {path}",
)
REBASE_FILE_EXAMPLES = (
    "cat {path}", "head -n 10 {path}", "tail -n 10 {path}", "nl -ba {path}", "wc {path}", "stat {path}",
    "cmp {path} {other}", "diff -u {path} {other}",
    "git status --short -- {path}", "git diff -- {path}", "git ls-files --stage -- {path}",
    "git show :1:{path}", "git show :2:{path}", "git show :3:{path}",
    "git diff --no-ext-diff --no-textconv :2:{path} :3:{path}",
)
# Refused anywhere in a file command, quoted or not; a search or sed range admits them when quoted.
REBASE_SHELL_SYNTAX = r"[;&|()$\x60*?\[\]{}~\\#\r]"


def rebase_read_examples(paths):
    """The example commands for the assigned paths, each one the hook admits during a resolution."""
    lines = [path for path in paths if "\n" not in path and "\r" not in path]
    plain = [path for path in lines if not re.search(REBASE_SHELL_SYNTAX, path)]
    examples = []
    if lines:
        examples += [form.format(path=shlex.quote(lines[0])) for form in REBASE_SEARCH_EXAMPLES]
    if plain:
        first, last = shlex.quote(plain[0]), shlex.quote(plain[-1])
        examples += [form.format(path=first, other=last) for form in REBASE_FILE_EXAMPLES]
    return examples
