#!/usr/bin/env python3
# SPDX-License-Identifier: Apache-2.0
"""Pre-tool-use hook of a Codex session that harness/agent-run starts: it holds the session to the
rules of .claude/hooks/pretool.py, the one place they are written.

Reads Codex's PreToolUse event on stdin. The role is that of the environment variable NASHI_ROLE,
which harness/agent-run sets and a command of the session cannot change. A shell command is checked
as that role's Bash call; an apply_patch call as one Write or Edit for every file its patch adds,
updates, deletes or moves; view_image as a Read. Only explicitly listed calls can run.
Exit 0 allows the call; exit 2 rejects it with the reason on stderr. Codex runs the tool when a hook
fails in any other way, so every failure here ends with 2.
"""
import json
import os
import re
import shlex
import subprocess
import sys

from pretool import (
    REMOTE_TOOLS, SHELLS, cd_target, join_lines, lex, program, rebase_read_hint, record_rejection,
    simple_commands, strip_heredocs,
)

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.realpath(os.path.join(HERE, "..", ".."))
PRETOOL = os.path.join(HERE, "pretool.py")
ROLES = {"implementer", "probe-author", "spec-author", "reviewer", "planner"}
PATCH_FILE = re.compile(r"^\*\*\* (Add File|Update File|Delete File|Move to): (.+?)\s*$")
SHELL_TOOLS = {"Bash", "shell", "exec_command", "local_shell", "unified_exec"}
PATCH_TOOLS = {"apply_patch", "Edit", "Write"}
# Codex 0.177.1 dispatches nested tools individually. Its hook names concatenate
# namespace and function except for special cases such as goals and user requests.
ALLOWED = {"update_plan", "clockcurr_time"}
AGENT_AND_MCP_TOOLS = {
    "Agent", "Task", "spawn_agent", "list_agent_models",
    "multi_agent_v1send_input", "multi_agent_v1resume_agent", "multi_agent_v1wait_agent", "multi_agent_v1close_agent",
    "collaborationspawn_agent", "collaborationsend_message", "collaborationfollowup_task",
    "collaborationinterrupt_agent", "collaborationlist_agents", "collaborationwait_agent",
    "list_mcp_resources", "list_mcp_resource_templates", "read_mcp_resource",
}
REFUSED = {
    "request_user_input", "request_user_input_async", "send_message_to_user_async", "request_permissions",
    "get_goal", "create_goal", "update_goal", "clocksleep", "webrun", "image_genimagegen",
}


def deny(reason):
    sys.stderr.write("REJECTED by .claude/hooks/codex.py: " + reason + "\n")
    sys.exit(2)


def unique_fields(pairs):
    fields = {}
    for key, value in pairs:
        if key in fields:
            deny("duplicate field %r; failing closed." % key)
        fields[key] = value
    return fields


def patch_files(patch):
    """[(verb, path)] of every file header of an apply_patch text; refuses a patch that has none."""
    found = [m.groups() for m in map(PATCH_FILE.match, patch.splitlines()) if m]
    if not found:
        deny("the patch names no file (*** Add File / Update File / Delete File); failing closed.")
    return found


def pretool(event):
    """Runs the rules on one event of the shape Claude Code gives; ends the hook when they refuse it."""
    done = subprocess.run([sys.executable, PRETOOL], input=json.dumps(event), capture_output=True, text=True,
                          env=dict(os.environ, CLAUDE_PROJECT_DIR=ROOT, NASHI_CODEX_EXPLICIT_CD="1"), timeout=50)
    if done.returncode == 0:
        return
    sys.stderr.write(done.stderr or "REJECTED by .claude/hooks/pretool.py (exit %d)\n" % done.returncode)
    sys.exit(2)


# Only a literal absolute cd makes the command independent of the tool's launch
# directory. Keep the prefix in the event so the shared shell rules also see it.
CD_PREFIX = re.compile(r"^cd[ \t]+(?:--[ \t]+)?(?P<path>/[a-zA-Z0-9_./+@%:=,-]*|'[^'\n\r]+')[ \t]+&&[ \t]+")


def item_directory():
    item = os.environ.get("NASHI_ITEM")
    return os.path.join(ROOT, ".worktrees", item.replace("/", "_")) if item else ROOT


def guarded_source(command):
    command = command.rstrip()
    header, newline, body = command.partition("\n")
    if newline and (here := re.search(r"<<[ \t]*'([a-zA-Z_][a-zA-Z0-9_]*)'[ \t]*$", header)):
        tokens = lex(header)
        if (tokens and tokens[-2:] == ["<<", "'" + here[1] + "'"]
                and not any(word.startswith("#") for word in tokens)
                and tokens.count("<<") == 1 and body.split("\n").count(here[1]) == 1
                and body.split("\n")[-1] == here[1]):
            return header
    return command


def guarded_command(command):
    if "\n" in command:
        physical = lex(command)
        if physical is None or any(word.startswith("#") for word in physical):
            return False
    tokens = lex(join_lines(command))
    if tokens is None:
        return False
    for token in tokens:
        if not re.fullmatch(r"[;&|()<>\n]+", token):
            continue
        operators = re.findall(r"&&|\|&|[<>]+&?|[;&|()\n]", token)
        # A newline immediately after an AND or pipe operator continues that list.
        for index, operator in enumerate(operators):
            if operator in (";", "&"):
                return False
            if operator == "\n" and not (index and operators[index - 1] in ("&&", "|", "|&")):
                return False
        if "||" in token:
            return False
    return True


def uses_unchecked_directory(command, header):
    # Only the heredoc verified by guarded_source may contain inert data.
    if header != command.rstrip() and not any(
        program(words)[1] in SHELLS | REMOTE_TOOLS for words, _, _, _ in simple_commands(header)
    ):
        command = strip_heredocs(command)
    command = join_lines(command)
    if "OLDPWD" in command or "~-" in command:
        return True
    for words, _, _, _ in simple_commands(command):
        start, name = program(words)
        # The shared hook tracks cd, but it cannot resolve expansions or the shell's directory stack.
        if name in ("pushd", "popd"):
            return True
        if name == "cd":
            arguments = words[start + 1:]
            if (cd_target(arguments, default=None) in (None, "-")
                    or any(re.search(r"[$`*?\[{}~()]", word) for word in arguments)):
                return True
    return False


def directory_refusal(event, role, reason):
    hint = ""
    if "NASHI_REBASE_PATHS" in os.environ:
        reason = "during a rebase resolution, " + reason
        try:
            hint = rebase_read_hint(event, role, explicit_cd=True)
        except Exception:
            pass
    # With no verified directory, the raw command may refer to protected files.
    journal_event = dict(event, tool_input={})
    record_rejection(journal_event, role, reason, omit_command=True, form=True)
    deny(reason + hint)


def shell_directory(command, event, role):
    match = CD_PREFIX.match(command)
    if match:
        directory, = shlex.split(match["path"])
        if ("NASHI_REBASE_PATHS" in os.environ and directory == item_directory()
                and directory == os.path.realpath(directory)):
            # The shared rebase rule checks each command and accepts semicolon-separated reads.
            return directory
        source = guarded_source(command)
        if os.path.isabs(directory) and directory == os.path.realpath(directory) and guarded_command(source):
            if uses_unchecked_directory(command, source):
                directory_refusal(event, role, f"use explicit cd paths inside {item_directory()} in place of the previous directory, directory stack, or a computed target.")
            return directory
    prefix = shlex.join(["cd", "--", item_directory()])
    directory_refusal(event, role,
                      f"run a single command or an && chain starting with `{prefix} && ` and omit the workdir argument.")


def resume_workdir_sample(event, inp, command):
    """Observe only the fixed, read-only commands of the scratch resume check."""
    scratch = os.environ.get("NASHI_CODEX_WORKDIR_SAMPLE")
    if not scratch or os.environ.get("NASHI_ITEM"):
        return
    for key in ("direct", "nested"):
        output = shlex.quote(os.path.join(scratch, f"cwd-{key}"))
        if command == f"pwd -P > {output}":
            break
    else:
        return
    target = os.path.join(scratch, "workdir")
    fields = sorted(event)
    inputs = sorted(inp)
    matches = ([key for key in fields if event[key] == target]
               + ["tool_input." + key for key in inputs if inp[key] == target])
    path = os.path.join(scratch, f"sample-{key}.json")
    with open(path, "x", encoding="utf-8") as stream:
        json.dump(dict(fields=fields, input_fields=inputs, directory_fields=matches,
                       tool_name=event["tool_name"],
                       namespace=event.get("tool_namespace") or event.get("namespace")), stream)
    sys.exit(0)


def main():
    try:
        event = json.load(sys.stdin, object_pairs_hook=unique_fields)
        if not isinstance(event, dict):
            raise ValueError
    except ValueError:
        deny("hook input was not valid JSON; failing closed.")
    role = (os.environ.get("NASHI_ROLE") or "").strip()
    if role not in ROLES:
        deny("NASHI_ROLE names no role; a Codex session of this repository is started by harness/agent-run alone.")
    tool = event.get("tool_name")
    if not isinstance(tool, str) or not tool:
        deny("missing or invalid tool_name; failing closed.")
    inp = event.get("tool_input")
    cwd = event.get("cwd") or ROOT
    base = {"cwd": cwd, "hook_event_name": "PreToolUse", "agent_type": "nashi-" + role,
            "session_id": event.get("session_id")}
    if tool in SHELL_TOOLS:
        command = inp.get("command") if isinstance(inp, dict) else None
        if isinstance(command, list):
            command = shlex.join(str(word) for word in command)
        if not isinstance(command, str) or not command.strip():
            deny("the shell call carries no command text; failing closed.")
        resume_workdir_sample(event, inp, command)
        checked = dict(base, tool_name="Bash", tool_input=dict(inp, command=command))
        checked["cwd"] = shell_directory(command, checked, role)
        pretool(checked)
    elif tool in PATCH_TOOLS:
        patch = inp.get("command") if isinstance(inp, dict) else None
        if not isinstance(patch, str):
            deny("the patch call carries no patch text; failing closed.")
        files = patch_files(patch)
        relative = next((path for _, path in files if not os.path.isabs(path)), None)
        if relative is not None:
            event = dict(base, tool_name="Edit", tool_input={"file_path": relative})
            directory_refusal(event, role,
                              f"write every patch path as an absolute path, starting with {item_directory()}/ for item files.")
        for verb, path in files:
            pretool(dict(base, tool_name="Write" if verb in ("Add File", "Move to") else "Edit", tool_input={"file_path": path}))
    elif tool == "view_image":
        path = inp.get("path") if isinstance(inp, dict) else None
        if not isinstance(path, str) or not path.strip():
            deny("view_image carries no path; failing closed.")
        if not os.path.isabs(path):
            directory_refusal(dict(base, tool_name="Read", tool_input={"file_path": path}), role,
                              f"write the image path as an absolute path, starting with {item_directory()}/ for item files.")
        pretool(dict(base, tool_name="Read", tool_input={"file_path": path}))
    elif tool in AGENT_AND_MCP_TOOLS or tool.startswith("mcp__"):
        deny("%r: a worker starts no agent and reaches no MCP server (PROMPT.md §4)." % tool)
    elif tool in REFUSED:
        deny("%r: unavailable to workers." % tool)
    elif tool in ALLOWED:
        if not isinstance(inp, dict):
            deny("%r requires a tool_input object; failing closed." % tool)
    else:
        deny("unlisted tool %r; failing closed." % tool)
    sys.exit(0)


if __name__ == "__main__":
    try:
        main()
    except SystemExit:
        raise
    except BaseException as error:  # a bug in the hook must not open the gate
        sys.stderr.write("REJECTED by .claude/hooks/codex.py: the hook failed (%s: %s); failing closed.\n" % (type(error).__name__, error))
        sys.exit(2)
