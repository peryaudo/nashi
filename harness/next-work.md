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
- `runnable` contains objects with string fields `id`, `kind` and `goal`
  and integer field `milestone` in backlog order. The item milestone is the
  number of its enclosing `## M<n> ...` section, or the current milestone
  if it has no such section. The same rule governs close and stuck commits.
  An object of an item whose line stands under a heading that begins
  `## M<n> First app first` also has `first_app: true`; no other object has
  the field.
  It includes every open item without a worktree or a listed
  prerequisite. Only the dispatcher knows which of these items are held,
  so the command's usual 20-item limit does not apply to this snapshot.

- `first_app_listed` is `true` when an open or stuck line stands under a
  `## M<n> First app first` heading, and is absent otherwise. What the
  dispatcher does with both fields is in harness/run-priority.md.
- The first rank starts at the first open or stuck line of kind `app` under a
  first-app heading and holds every open or stuck line that line reaches by
  `after=`, over any number of steps, under any heading. `first_rank` is the
  sorted array of their IDs, blocked, stuck and running ones included, and each
  object of `runnable` among them has `first_rank: true`. Without such an `app`
  line both fields are absent.

Item lines start with `- [ ]`, `- [!]` for stuck, or `- [x]` for completed.
The checkbox is followed by the kind (`area`, `baseline`, `fix`, `fuzz` or `app`),
the item ID, an optional `after=<id>,...` field, and ` -- ` plus the goal.
Stuck lines written by the tool append ` -- stuck: <reason>`. The dispatcher
watch uses this format when reading queue transitions from main's history.

A planner pause is a single line `- pause: <reason> review=<ISO-8601 time>`.
The reason must contain text. The review value must be an ISO-8601 date
and time using `T`, with an optional UTC offset. A time without an offset
is UTC. On a valid line the optional `planner_pause` object has `reason`
and `review` strings and a Unix timestamp `review_at`. A malformed or
duplicate line yields `error` and `line` strings in that object. The
snapshot always includes the underlying runnable queue. The ordinary
command returns an empty runnable list during a valid pause.
