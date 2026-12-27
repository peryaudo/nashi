# Recordings of an item's test app

A `fix` or `area` item gets the oracle's recordings of a test app of its own
without a worker making an oracle request. The implementer writes and commits
the app and a request file. `harness/flows/fix.py` then runs
`harness/app-recording <milestone> <item-id>` at the root of the item
worktree, after the implementer's steps and before it records Work as
complete, when the worktree holds the item's request file. A baseline item
runs no such step. An `app` item has "Private scenarios" below in its place.

## Request file

`Tests/app-recordings/<slug>.json`, where `<slug>` is the item id with `/`
replaced by `_`:

```json
{"version": 1, "source": "Tests/DemoApp",
 "recordings": [{"kind": "app-scenario", "steps": 1}, {"kind": "app-launch"}]}
```

An `app-scenario` entry may also name `measurements` ("Measurements" below).
No other field is allowed, and no kind may be named twice. `source` is a
directory below `Tests/` whose components hold ASCII letters, digits, `_` and
`-`. Its files and the request file are committed before the flow asks.

A version 2 request groups multiple test-app sources. Each `apps` entry has the same
`source` and `recordings` fields as version 1. Sources must be distinct and may not
contain one another. The flow runs up to eight recordings in request order and reuses
current results when an interrupted batch resumes.

```json
{"version": 2, "apps": [
  {"source": "Tests/FirstApp", "recordings": [{"kind": "app-scenario"}]},
  {"source": "Tests/SecondApp", "recordings": [{"kind": "app-scenario"}]}
]}
```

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

A step of the scenario is a `launch`, `tap`, `press`, `swipe`, `type`, `rotate`, `permission` or `relaunch`; `press` is a
long press of `duration` 0.5 to 3 seconds, and `swipe` drags one finger from the place of a tap by `by`
points and rests before it lifts (oracle/README.md):

```json
{"id": "up", "action": "swipe", "point": [0.5, 0.86], "by": [0, -300],
 "wait": {"snapshot": {"fixtures": [], "changed": false}}}
```

A `rotate` step can leave the simulator's window unchanged
(`docs/known-gaps/NashiHost/Orientation.md`). The recording reports the device readback,
the before and after window sizes, and the first observed change within five seconds
(oracle/README.md, “App scenario”). Set `"windowMustFollow": true` on a rotate step to
fail before its normal wait if the window does not take the requested shape.
The failure names the size and does not increment the item's refusal count.
An app that must be recorded turned can provide a button that sets the orientations
it answers and calls `requestGeometryUpdate` on its window's scene. Tap that button and
use a snapshot wait that matches a `UIWindow` of the turned size.

A `relaunch` step ends the app and launches it again with the data it has kept. It has a `wait` like that of
the launch and no other field, is never the first step, and a scenario holds at most three (oracle/README.md):

```json
{"id": "again", "action": "relaunch", "wait": {"snapshot": {"fixtures": [], "changed": false}}}
```

## Measurements

Numbers of what stands in the simulator's whole-screen picture after a step:

```json
{"kind": "app-scenario", "steps": 2,
 "measurements": [
   {"step": "open", "rect": [16, 120, 200, 40]},
   {"step": "open", "line": "horizontal", "at": [0, 200.5], "pixels": 128}
 ]}
```

`step` is the id of a recorded step. `rect` is `[x, y, width, height]` in points of the screen; a
`line` is one pixel wide, `horizontal` or `vertical`, begins at `at` (points) and is `pixels` long,
at most 128. A request takes at most 60 rectangles and 40 lines. Points become pixel edges at 3
pixels a point, rounded half up, and a measurement that leaves the screen or holds no pixel is
refused. So is a step with the device on its side.

The flow then asks with `--screenshots`. The daemon puts the pictures in the bucket, the flow reads
them into a directory outside every worktree that it removes when it ends, also by SIGTERM, SIGINT
or SIGHUP, and no worker is given a picture or its name. `<source>/recorded-trees.json` is
committed as it would be without pictures, and the numbers as `<source>/recorded-pixels.json`,
protected like the other recordings (version 1):

```json
{"version": 1, "input": "<hash of the source, the entry and the measurements>",
 "measurements": [
  {"step": "open", "request": {"step": "open", "rect": [16, 120, 200, 40]}, "scale": 3,
   "size": [1206, 2622], "profile": "sRGB", "pixels": 72000,
   "mean": [242.5, 242.5, 247.0], "darkest": [0, 0, 0], "lightest": [255, 255, 255]},
  {"step": "open", "request": {"step": "open", "line": "horizontal", "at": [0, 200.5], "pixels": 2},
   "scale": 3, "size": [1206, 2622], "profile": "sRGB", "values": [[255, 255, 255], [198, 198, 200]]}
 ]}
```

Entries are in the order of the request. A color is `[red, green, blue]` as the picture stores it,
in 8 bits (a 16-bit picture is rounded); `profile` is the picture's own color profile (`sRGB`, the
name of its ICC profile, or `null`), by which no value is converted. `darkest` and `lightest` are the
first pixels, row by row, of the lowest and highest luminance (Rec. 709 weights of the stored
values); `mean` is per channel to two places.

When only the measurements change, the pictures of the same input are measured again without a run
on the simulator, as long as the bucket has them; otherwise the app is recorded again. A change of
the source, the entry or the measurements removes the old file first, so a refusal leaves no numbers
of an earlier request. A picture that is gone after a new run, or cannot be read, is a refusal that
says so. Apps marked private are under `apps/`, which `source` cannot name, so nothing of them is
measured into git.

## Commits

Each response is committed as `harness/oracle-request` printed it (without the pictures' names,
when the request has measurements), one commit
each, with the trailer `App-Recording-Input`. It names the committed source,
without its recordings, and the request entry. A later step asks again only
when that value changes or the file is not the one committed.

Only the flow writes the three paths above and `recorded-pixels.json`. The pre-tool hook refuses a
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
the step cannot use. An explicit `windowDidNotTurn` failure is reported with
`final: false` and leaves the count unchanged.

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
holds the head and the rest. The worker is handed at most two counted refusals
for the same goal. The third is `final`. Across runs,
`harness/state/app-recording-refusals/<slug>` stores the decimal count, a space,
the lowercase SHA-256 hash of the UTF-8 goal text, and a newline. The goal
comes from the item's line in committed main's `BACKLOG.md`, without any
stuck reason. A changed goal or an old count with no hash starts at one on
the next counted refusal. A missing item line fails the step without updating
the refusal files. Beside the count, `<slug>.error.txt`
holds the UTF-8 error from the latest refusal report. The first implementer
task of the next run names that file. A successful recording step clears the
error file. A step still waiting or with no recording request leaves it in place.

## Private scenarios, version 1

An app that `apps/PINS.json` marks `private` can have several scenarios,
`apps/<app>/private/scenarios/<name>/`, each with `scenario.json`, `fixtures/`
and `recorded-trees.json` (oracle/README.md, "App scenario"). `<name>` holds
ASCII letters, digits, `_` and `-`. Git ignores all of it. The private
directory of the root checkout holds it for good.

### What an item's worktree gets and gives back

`harness/item` runs `harness/private-scenarios start|end <item-id>`, in a
repository that has `apps/`.

- `start`, for a new worktree, copies every `apps/<app>/private/` of the root
  into the worktree, and keeps what the item's goal in `BACKLOG.md` names:
  - a scenario, as `--scenario <name>`, `scenarios/<name>`, or a word of
    `for <v> in <words>;` where the goal also says `--scenario $<v>`;
  - a directory beside `scenarios/`, as `private/<dir>/`.
- `end`, before `park` and `abandon` remove the worktree, brings back to the
  root each file of the named directories that the item added, changed or
  removed, and nothing else. A named directory that is gone from the worktree
  as a whole stays in the root.

Both stop on an entry that is neither a file nor a directory, and the worktree
then stays (`end`) or is not made (`start`).

The state is `harness/state/private-scenarios/<slug>.json`:
`{"version": 1, "item": ..., "scenarios": [...], "directories": [...],
"baseline": {"<app>": {"<path below private/>": "<digest>"}}}`.

### Files the repository leaves out

A scenario may hold `assets.json` beside `scenario.json` (oracle/README.md,
"Assets"). `harness/item` copies it with the scenario; the directory it names is
outside the repository and the same for every worktree.
`harness/private_text.py` reads those of the root checkout and of the
committing worktree: a worker's commit is refused that carries the name of a
file or directory of the assets (5 characters or more, and a file's name without
its suffix of 8 or more) that main does not hold, a staged file so named or with
an asset's content, or lines of a text asset as of the clone. A directory that
cannot be read stops every worker's commit.

### Recording

For an `app` item whose goal names scenarios, the flow runs
`harness/app-recording` after the implementer's steps. Each named scenario that
has a `scenario.json` is asked for, with
`harness/oracle-request --kind app-scenario --app <app> --scenario <name>`,
when its `scenario.json`, its `fixtures/` or its `recorded-trees.json` differs
from what was last recorded. `recorded-input` beside them holds that: two
lines, the digest of the two inputs and the digest of the recording. With an
`assets.json` the first line ends with the assets' `assets_sha256`, and an
answer of the daemon without that value is a harness failure. Nothing is
committed. A refusal counts with those of a test app. The implementer is given
the recordings' paths, the numbers of steps, unmatched requests and missing
files, or the path of the scenario's `oracle-error.txt`.

After such a step, an `app` item with nothing to commit, whose branch holds
main's tip and whose command passes, ends as `landed`.
