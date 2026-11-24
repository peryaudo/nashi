<!-- SPDX-License-Identifier: Apache-2.0 -->
# The comparator

`tools/conform` judges what the probes recorded on Linux against the goldens recorded by the oracle
(PROMPT.md §7.3, §7.4, §2.3.4; PROMPT_AMENDMENTS items 1 and 14). The rules are in `compare.py`, the
judging in `judge.py`, and the tests in `test_*.py` (`tools/conform --selftest`; `--ratchet`, and so
`make check`, runs them before it trusts a verdict). The tests run with their address space capped
at 2 GiB, so a test that allocates without limit fails alone (RULEBOOK R47).

This file is the contract for whatever writes the documents the comparator reads: ProbeKit
(`conformance/ProbeKit/README.md` describes the document it writes), the oracle run, and the Linux
probe runner.

## Where things are

| What | Path |
|---|---|
| Public probe `<id>` = `<Module>/<Area>/<name>` | `conformance/probes/<id>.swift` |
| Holdout probe | `conformance/holdout/<id>.swift` |
| Golden | `conformance/goldens/<id>.json`, holdout `conformance/goldens/_holdout/<id>.json` |
| Linux result | `<results>/<id>.json`, holdout `<results>/_holdout/<id>.json`; `<results>` is `.build/conform/results` or `--results` |
| Quarantine | `conformance/quarantine.txt`: one probe id as the first word of a line, anything after it is a note; `#` starts a comment |
| Passing probes | `conformance/PASSING.txt`, holdout `conformance/goldens/_holdout/PASSING.txt`: sorted ids, same format |
| Counts | `conformance/STATUS.json` |

An id has exactly three components of letters, digits, and `_` (as `tools/gen-registry` requires)
and belongs to one set only. Files and directories whose names start with `.` are not probes and are
skipped, as `tools/gen-registry` skips them. The holdout list of passing probes
is kept beside the holdout goldens so that the names of holdout probes stay out of the files
implementers read; `STATUS.json` holds counts only.

## A tree that cannot be judged

Nothing is judged, nothing is written, and the exit code is 2 when:

- there is no `conformance` directory, or `conformance/probes` or `conformance/holdout` is missing
  (a set without probes is an empty directory, as for `tools/gen-registry`), is not a directory, or
  holds a symbolic link, a directory that cannot be read, or a `.swift` file that is not at
  `<Module>/<Area>/<name>.swift`. Only `--ratchet` runs without the two directories: a listed probe
  it cannot find violates the ratchet;
- an id exists in both sets;
- `quarantine.txt` or a list of passing probes cannot be read, has a first word that is not a probe
  id, or lists an id twice. A missing `quarantine.txt` excuses no probe;
- `STATUS.json` is not exactly what the comparator writes, or it exists and a list of passing probes
  that the run it records wrote is gone. With neither file, no run has been recorded and nothing is
  listed;
- the filter is not `<Module>[/<Area>[/<name>]]`, or the `--results` directory does not exist.

No file larger than 16 MiB is read; such a document is unreadable, such a list is an error.

## Documents

A golden and a Linux result are both the result document ProbeKit writes:

```json
{
  "probe": "Combine/Operators/map_basic",
  "schema": 1,
  "source_sha256": "<64 hexadecimal digits>",
  "records": [
    {"key": "values", "kind": "value", "value": [2, 4, 6]},
    {"key": "tree", "kind": "snapshot", "value": {"class": "UIView", "...": "..."}}
  ],
  "screenshots": []
}
```

The host that runs a probe may add:

- `"status"`: absent or `"ok"` for a run that finished; `"trap"` with `"trap": "<API name>"` when
  `nashiUnimplemented` stopped the probe on Linux, in which case no records are needed. Any other
  status (a crash, a timeout) is a failure, and so is a trap without the name. A golden has status
  `"ok"` or none.

The host that runs a probe, on the Mac and on Linux, must add:

- `"source_sha256"`: the SHA-256 of the bytes of the probe source the document was produced from, in
  lowercase hexadecimal; anything else in the field is malformed. A golden of another version of the source is `NO_GOLDEN` (it needs an
  oracle run); a result of another version is `FAIL`; a document without the field is malformed.

`probe` must be the probe's id and `schema` must be `1` in both documents. `records` are compared
in order, key by key; a key is a non-empty string and is recorded once. A golden without records
compares nothing and is malformed. Other top-level fields (`screenshots`) are ignored. An object
that states a key twice makes its document unreadable.

Numbers are read as exact decimals. ProbeKit writes an integer without a fractional part and a
floating-point number always with one, so the two are different types: `2` never matches `2.0`, and
an integer matches only the same integer under every rule below. Non-finite numbers arrive as the
strings ProbeKit writes and match as strings; the literals `NaN` and `Infinity` are not JSON and
make a document unreadable. So does a number spelled with more than 64 characters or with an
exponent beyond ±400: it is refused by its spelling, before anything is computed from it. No
`Double` and no 64-bit integer comes near either bound.

### Record kinds

The kind chooses the rule of §7.3. It must be the same on both sides, an unknown kind never passes,
and a missing kind is `value`. Nothing is inferred from key names outside a snapshot. ProbeKit
writes `value` and `snapshot` today; until it writes the other kinds, a rectangle, a color, a sample
point, or a text measurement recorded with `r.record` is held to the `value` rule, which is stricter.

| `kind` | Value | Rule |
|---|---|---|
| `value` | any JSON | Exact; two floating-point numbers may differ by 1e-6, or by 1e-6 of the golden |
| `geometry` | any JSON | Every number within one pixel, 1/scale pt |
| `color` | any JSON, components in 0...1 | Every number within 1/255 |
| `sample` | any JSON, components in 0...1 | Every number within 2/255 |
| `text` | object with `"lines"` | See below |
| `snapshot` | a node or an array of nodes | See below |

A `geometry` or `snapshot` record may carry `"scale"`, which is 1, 2, or 3 and must be the same on
both sides. Without it one pixel is 1/3 pt, the smallest pixel of any iOS device, so the default can
only be too strict.

The limits are those of the §7.3 table exactly (1/3, 1/255, 2/255 as fractions, not rounded). Recorded
values are rounded to 6 decimal places (§7.1), and the limits are not widened for that: two recorded
values pass only if their own difference is within the limit.

### Text measurement

`{"lines": [{"range": [location, length], "width": w, "height": h}, ...], "width": w, "height": h}`

- With the test fonts: everything is compared as a `value`, except that numbers under a key named
  `width`, `height`, or `size` may differ by 0.5 pt. So the number of lines and the ranges are exact.
- For a probe whose area is `SystemFont` (`<Module>/SystemFont/...`): the number of lines must match
  and the lines themselves are not compared; numbers under `width`, `height`, `size` outside `lines`
  may differ by the larger of 5% of the golden and 2 pt; everything else is compared as a `value`.
  Only `text` records are loosened under `SystemFont/`.

### Snapshots

A node is an object with a string `class` and optionally `children` (an array of nodes). All other
fields are compared as a `value`, except, at any depth inside the node:

- numbers under `frame`, `bounds`, `position`, `rootFrame`: one pixel;
- numbers under `color` or a key ending in `Color`: 1/255.

Nodes whose `class` is `"<private>"` are not compared and need not exist on both sides. In every
child list a private node is replaced by its own children (repeatedly), and the resulting lists of
public nodes are compared in order. A public node that had a private node between itself and the
node it is compared under is compared by `rootFrame` (its frame in the coordinates of the snapshot's
root, which it must then carry) instead of `frame`, and its `layer.position` is not compared.
Elsewhere `rootFrame` is ignored.

## Results

Decided in this order: `QUARANTINED` (listed in `quarantine.txt`); `NO_GOLDEN` (no golden, or one
of another version of the probe source); `FAIL` (the golden or the probe source is unreadable or
malformed; there is no result, or it is unreadable, malformed, or of another version of the source);
`TRAP` (the result says so; a malformed golden, or a result that is malformed as a trap, is `FAIL`
even then); `FAIL` (the run did not finish, or there is a difference); `PASS`.

## Modes

- **Plain** (`make conform`): exits 0 only if every probe judged is `PASS` or `QUARANTINED`, no listed
  probe in scope has stopped passing, and (with `--holdout`) no area's public and holdout pass rates,
  taken over the non-quarantined probes, differ by more than 10 points. A filter that matches no
  probe fails. It adds passing probes to the lists, removes quarantined ones, and never removes a
  probe that fails. It replaces the `STATUS.json` counts of the areas and sets it judged in full; the
  holdout counts of an area judged without its holdout stay as the last holdout run left them, unless
  the number of its holdout probes has changed since. `--no-write` suppresses both, and so does
  `--results`: results from another directory are not a record of this tree.
- **`--ratchet`**: every listed probe, public and holdout, must exist and pass unless quarantined.
- **`--gate --holdout --filter <Module>/<Area>`** (PROMPT_AMENDMENTS item 14): the area has at least
  one public and one holdout probe, every non-quarantined probe of it passes, its pass rates are
  within 10 points, and the ratchet holds over the whole tree. A set whose probes are all
  quarantined verifies nothing and has no pass rate to compare, so it closes the gate too.

`--ratchet` and `--gate` write nothing, so the merge queue's worktree stays clean. Holdout probes are
never named and their differences never printed, in reports and in diagnostics alike; only counts
and area names are.

`STATUS.json` holds, per module and area, the counts of each set. `total` and the counts of a module
are the public probes, which is what `tools/readme-status` shows; the holdout is counted apart in
`holdout_total` and in each module's `holdout`.

Exit codes: 0 everything judged passes, 1 something does not, 2 the request or the tree is unusable.

## Not here yet

- The comparator reads Linux results; it does not build or run probes. The Linux probe runner must
  write fresh results before a verdict means anything, and a probe without a result is `FAIL`.
- `conformance/regressions/` (§7.7) is not judged; its format arrives with the fuzzers.
- There is no per-directory tolerance override; loosening one needs an ADR (§7.3) and a change here.
- No probe is skipped for a missing optional library (PROMPT_AMENDMENTS item 20): no path for such
  probes is defined yet, so every probe is judged.
- The judge cannot tell a tree whose `STATUS.json` and lists of passing probes were all removed from
  one that was never judged; the hooks keep tool calls from those files (PROMPT_AMENDMENTS item 15).
