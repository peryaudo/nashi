# Dispatch queue snapshot, version 1

`tools/dispatch` and `harness/flaky` send the committed text of `main:BACKLOG.md` to
`tools/next-work --stdin`. Malformed item checkboxes and duplicate IDs cause
a diagnostic and a nonzero exit. On success stdout contains one JSON object.

- `milestone` is the integer number of the current milestone.
- `listed` contains the sorted IDs of all open and stuck lines, including
  blocked and running items. A completed line counts as absent.
- `item_lines` maps all item IDs, including completed lines, to zero-based
  line indexes in the input.
- `running` contains the sorted slugs of item branches with worktrees.
- `runnable` contains objects with string fields `id`, `kind` and `goal` in
  backlog order. It includes every open item without a worktree or a listed
  prerequisite. Only the dispatcher knows which of these items are held,
  so the command's usual 20-item limit does not apply to this snapshot.

Item lines start with `- [ ]`, `- [!]` for stuck, or `- [x]` for completed.
The checkbox is followed by the kind (`area`, `baseline`, `fix`, `fuzz` or `app`),
the item ID, an optional `after=<id>,...` field, and ` -- ` plus the goal.
Stuck lines written by the tool append ` -- stuck: <reason>`. The dispatcher
watch uses this format when reading queue transitions from main's history.
