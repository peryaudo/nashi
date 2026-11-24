<!-- SPDX-License-Identifier: Apache-2.0 -->
# The comparator

`tools/conform` judges what the probes recorded on Linux against the goldens recorded by the oracle
(PROMPT.md §7.3, §7.4, §2.3.4; PROMPT_AMENDMENTS items 1 and 14). The rules are in `compare.py`, the
judging in `judge.py`, and the tests in `test_*.py` (`tools/conform --selftest`; `--ratchet`, and so
`make check`, runs them before it trusts a verdict).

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
| Quarantine | `conformance/quarantine.txt`: one probe id at the start of a line; `#` starts a comment |
| Passing probes | `conformance/PASSING.txt`, holdout `conformance/goldens/_holdout/PASSING.txt`: sorted ids |
| Counts | `conformance/STATUS.json` |

An id has exactly three components of letters, digits, and `_` (as `tools/gen-registry` requires)
and belongs to one set only. Files and directories whose names start with `.` are not probes and are
skipped, as `tools/gen-registry` skips them. The holdout list of passing probes
is kept beside the holdout goldens so that the names of holdout probes stay out of the files
implementers read; `STATUS.json` holds counts only.

## Documents

A golden and a Linux result are both the result document ProbeKit writes:

```json
{
  "probe": "Combine/Operators/map_basic",
  "schema": 1,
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
  status (a crash, a timeout) is a failure. A golden has status `"ok"` or none.
- `"source_sha256"`: the hash of the probe source the document was produced from. If present it
  must be the hash of the current source. A golden that fails this is `NO_GOLDEN` (it needs an
  oracle run); a result that fails it is `FAIL`.

`probe` is required in a result and must be the probe's id. `schema` must be the same on both sides.
`records` are compared in order, key by key. Other top-level fields (`screenshots`) are ignored.

Numbers are read as exact decimals. ProbeKit writes an integer without a fractional part and a
floating-point number always with one, so the two are different types: `2` never matches `2.0`.
Non-finite numbers arrive as the strings ProbeKit writes and match as strings. A number too large or
too small to compare (an exponent beyond about ±999999) makes its document malformed.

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

A `geometry` or `snapshot` record may carry `"scale"`, a positive number that must be the same on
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

Decided in this order: `QUARANTINED` (listed in `quarantine.txt`), `NO_GOLDEN` (no golden, or a
stale one), `TRAP` (the result says so), `FAIL` (no result, an unreadable or malformed document,
a run that did not finish, or a difference), `PASS`.

## Modes

- **Plain** (`make conform`): exits 0 only if every probe judged is `PASS` or `QUARANTINED`, no listed
  probe in scope has stopped passing, and (with `--holdout`) no area's public and holdout pass rates,
  taken over the non-quarantined probes, differ by more than 10 points. It adds passing probes to the
  lists, removes quarantined ones, and never removes a probe that fails. It replaces the `STATUS.json`
  counts of the areas and sets it judged in full. `--no-write` suppresses both.
- **`--ratchet`**: every listed probe, public and holdout, must exist and pass unless quarantined.
- **`--gate --holdout --filter <area>`**: every area under the filter needs at least one
  non-quarantined probe in each set, all of them passing, rates within 10 points, and the ratchet must
  hold over the whole tree.

`--ratchet` and `--gate` write nothing, so the merge queue's worktree stays clean. Holdout probes are
never named and their differences never printed; only counts and area names are.

## Not here yet

- The comparator reads Linux results; it does not build or run probes. The Linux probe runner must
  write fresh results before a verdict means anything, and a probe without a result is `FAIL`.
- `conformance/regressions/` (§7.7) is not judged; its format arrives with the fuzzers.
- There is no per-directory tolerance override; loosening one needs an ADR (§7.3) and a change here.
