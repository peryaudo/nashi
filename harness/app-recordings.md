# Recordings of an item's test app, version 1

A `fix` or `area` item gets the oracle's recordings of a test app of its own
without a worker making an oracle request. The implementer writes and commits
the app and a request file. `harness/flows/fix.py` then runs
`harness/app-recording <milestone> <item-id>` at the root of the item
worktree, after the implementer's steps and before it records Work as
complete, when the worktree holds the item's request file. A baseline item
runs no such step.

## Request file

`Tests/app-recordings/<slug>.json`, where `<slug>` is the item id with `/`
replaced by `_`:

```json
{"version": 1, "source": "Tests/DemoApp",
 "recordings": [{"kind": "app-scenario", "steps": 1}, {"kind": "app-launch"}]}
```

No other field is allowed, and no kind may be named twice. `source` is a
directory below `Tests/` whose components hold ASCII letters, digits, `_` and
`-`. Its files and the request file are committed before the flow asks.

| `kind` | Request | Response committed at |
|---|---|---|
| `app-scenario` | `harness/oracle-request --kind app-scenario --source-directory <source> [--steps <n>]` | `<source>/recorded-trees.json` |
| `app-launch` | `harness/oracle-request --kind app-launch --app-source <source>/src` | `<source>/recorded-launch.json` |
| `app-launch`, `<source>` without `src/` | `harness/oracle-request --kind app-launch --app-source <source>` | `<source>.recorded-launch.json` |

On a branch that changes `harness/oracle-daemon`, an `app-scenario` request
adds `--checkout-daemon`, so that the item's own daemon answers it.

`app-scenario` needs the directory the scenario runner reads: `scenario.json`,
`src/` and `fixtures/` (oracle/README.md, "App scenario"). `steps` is the
number of the scenario's steps to run, from 1 to 30; 1 gives the tree at
launch when the first step is the launch, and without it all steps run.
`tools/app-scenario --source-directory <source>` reads the recorded trees, and
`tools/app-launch-log <app directory> <response>` the launch log.

## Commits

Each response is committed as `harness/oracle-request` printed it, one commit
each, with the trailer `App-Recording-Input`. It names the committed source,
without its recordings, and the request entry. A later step asks again only
when that value changes or the file is not the one committed.

Only the flow writes the three paths above. The pre-tool hook refuses a
worker's write or removal, `harness/run-flow` stops an implementer step that
changed one, and `harness/land` treats an uncommitted change to one as
protected.

## Step report

The command prints one JSON line.

| Exit | Report | Flow |
|---|---|---|
| 0 | `{"status":"none"}`, no request file | Go on. |
| 0 | `{"status":"current","paths":[...]}` | Go on. |
| 0 | `{"status":"recorded","paths":[...]}` | Give the implementer the paths, then Review. |
| 0 | `{"status":"waiting","paths":[...]}`, the oracle did not answer | End `waiting-for-oracle`. |
| 1 | `{"status":"refused","error":"...","final":false}` | Give the implementer the error. |
| 1 | `{"status":"refused","error":"...","final":true}` | End `stuck` with the error. |
| 1 or 2 | no report, a diagnostic on stderr | End `stuck`, a harness failure. |

A refusal is the daemon's answer with exit 2 or 4, or a request file or tree
the step cannot use.

The error of a scenario whose test failed begins with its head, which
`oracle/OracleHost/app_scenario.py` writes and the report keeps in front:

```
Failed step: <step id, or (unknown)>
Labels of the last tree the app showed:
  "<accessibility label or text, as a JSON string>"

```

One label a line, each once, in the tree's order, at most 40 of at most 100
characters, then `[<n> more]`; `(none)` for a screen without a label and `(no
tree recorded)` where the app gave none. An empty line ends the head. A line
whose only error is `(null)` is left out, both of the report and of what the
Mac keeps of `xcodebuild`'s output. An error too long to hand over keeps,
after the head, the lines that name an error, its beginning (the app's log and
the failed step's snapshot) and its end.

For an app marked private the daemon answers with no text of the app: the
error names only `apps/<name>/private/oracle-error.txt`, the ignored file that
holds the head and the rest. The worker is handed at most two refusals per item; the
third is `final`. The count is kept across runs in
`harness/state/app-recording-refusals/<slug>`.
