<!-- SPDX-License-Identifier: Apache-2.0 -->
# The comparator

`tools/conform` judges what the probes recorded on Linux against the goldens recorded by the oracle
(PROMPT.md §7.3, §7.4, §7.6, §4.2, §2.3.4). The rules are in `compare.py`, the
judging in `judge.py`, and the tests in `test_*.py` (`tools/conform --selftest`; `--ratchet`, and so
`make check`, runs them before it trusts a verdict): `test_compare.py` for the rules,
`test_conform.py` for the judging, `test_entries.py` for the kinds of file-system entry,
`test_baseline.py` for the gate of a baseline area, `test_discard.py` for `--discard` and the
oracle daemon's `--forget`, `test_reading.py` for the one reading of a tree, `test_target_areas.py`
for the areas judged on the build for the Nashi target, `test_goldens.py` for `--goldens`, and `test_contract.py` for the text of this file. The tests run with their address space capped
at 2 GiB, so a test that allocates without limit fails alone (PROMPT.md §4.8).

This file is the contract for whatever shares a format or a convention with the comparator
(`.claude/agents/nashi-implementer.md` R51): ProbeKit, the oracle run, and the Linux probe runner
for the result document;
`tools/gen-registry` for what a probe file is; the oracle run for the line format of
`quarantine.txt`; `tools/readme-status` for `STATUS.json`. Each of them must cite this file and
test its own side against it; the
comparator's own tests (`test_contract.py`) hold the comparator to the text of this file, not to
what another tool does.

## Versions

Each convention has a number, which rises with every incompatible change of its section here, in
the same unit of work as the code that follows it.

| Convention | Sections | Version |
|---|---|---|
| Result document | "Documents", "Record kinds", "Text measurement", "Snapshots" | `schema` 1 |
| Probe files and lists | "Where things are", "A tree that cannot be judged", "Entries that are not regular files" | `layout` 1 |
| Counts | "STATUS.json" | `status` 2 |

`schema` is written in every result document. `layout` and `status` are written nowhere but here
and in `judge.py`; a tree and a `STATUS.json` are always of the current version. `layout` 1 is the
first numbered statement of that convention: it adds the rules on letter case, on the first
character of a module and an area, on entries that are not regular files, and on other spellings of a
golden's or a result's path to what was written here before it had a number. `status` 2 adds the
member `build` of an area; a file of `status` 1 is the file of `status` 2 in which no area was
judged on the build for the Nashi target, so no file had to be written again.

## Where things are

| What | Path |
|---|---|
| Public probe `<id>` = `<Module>/<Area>/<name>` | `conformance/probes/<id>.swift` |
| Holdout probe | `conformance/holdout/<id>.swift` |
| Golden | `conformance/goldens/<id>.json`, holdout `conformance/goldens/_holdout/<id>.json` |
| Linux result | `<results>/<id>.json`, holdout `<results>/_holdout/<id>.json`; `<results>` is `.build/conform/results` or `--results` |
| Quarantine | `conformance/quarantine.txt`, holdout `conformance/goldens/_holdout/quarantine.txt`: one probe id as the first word of a line, anything after it is a note; `#` starts a comment |
| Passing probes | `conformance/PASSING.txt`, holdout `conformance/goldens/_holdout/PASSING.txt`: sorted ids, same format |
| Varying probes | `conformance/VARYING.txt`, holdout `conformance/goldens/_holdout/VARYING.txt`: one line per probe, sorted by id. Four fields separated by one space: probe id, UTC date (YYYY-MM-DD), number of passes and number of failures in the latest mixed observation. Both counts are positive and their sum is at most five. The lists are absent until first recorded. |
| Counts | `conformance/STATUS.json` |

An id has exactly three components of letters, digits, and `_` (ASCII only; a module and an area
start with a letter) and belongs to one set only. Files and directories whose names start with `.`
are not probes and are skipped, wherever they are in a probe tree and whatever kind of entry they
are; nothing below a skipped directory is looked at. An entry of a probe tree that is neither a
directory nor named `.swift` (in any letter case) is not a probe either: it is passed over and
never opened, unless it is a symbolic link, which no probe tree may hold (next section). The holdout list of passing probes
is kept beside the holdout goldens so that the names of holdout probes stay out of the files
implementers read; `STATUS.json` holds counts only.

Every name is matched exactly as it is spelled. A golden, a result, a list, or `STATUS.json` is
looked up by its one path and no other entry of its directory is opened, so a document under
another name (`<name>.json.bak`, `.<name>.json`) is not there: the probe is `NO_GOLDEN` or has no
result. A name that differs from a name on that path only in letter case is not passed over: the
file system of the oracle cannot hold both, and which of the two is meant cannot be told, so it is
reported and fails what it belongs to. For a golden or a result that is the probe ("Entries that
are not regular files");
for a fixed name it is the tree (next section).

## A tree that cannot be judged

Nothing is judged, nothing is written, and the exit code is 2 when:

- there is no `conformance` directory, or `conformance/probes` or `conformance/holdout` is missing
  (a set without probes is an empty directory), is not a directory, or
  holds a symbolic link, a directory that cannot be read, or a `.swift` file that is not at
  `<Module>/<Area>/<name>.swift`. Only `--ratchet` runs without the two directories: a listed probe
  it cannot find violates the ratchet;
- a probe tree holds a directory whose name ends in `.swift`, a `.swift` name that is not a regular
  file (a FIFO, a socket, a device; it is not opened), a name that ends in `.swift` in another
  letter case (`.SWIFT`, `.Swift`), or a directory or `.swift` name that differs only in letter
  case from another entry of its directory, whatever kind that entry is: the oracle builds on a
  file system that cannot hold both;
- an id exists in both sets, or an id of one set differs only in letter case from an id of the other;
- `conformance`, `conformance/goldens`, or `conformance/goldens/_holdout` is a symbolic link or,
  being there, not a directory; or one of them holds an entry that differs only in letter case
  from a name the comparator reads there (`probes`, `holdout`, `goldens`, `quarantine.txt`,
  `PASSING.txt`, `STATUS.json`, `VARYING.txt`, `OPTIONAL_LIBRARIES.txt`; `_holdout`; the holdout's `PASSING.txt`, `quarantine.txt` and `VARYING.txt`);
- `quarantine.txt`, a list of passing probes, or `STATUS.json` is there and is not a regular file
  (next section);
- `quarantine.txt` or a list of passing probes cannot be read, has a first word that is not a probe
  id, or lists an id twice; or the two quarantine lists list an id alike (the diagnostic gives
  how many, no id). A missing `quarantine.txt` excuses no probe;
- a varying list is unreadable, malformed, duplicated, or stored in a non-regular file, when
  an ordinary run or the nightly reads it;
- `STATUS.json` is not exactly what the comparator writes, or it exists and a list of passing probes
  that the run it records wrote is gone. With neither file, no run has been recorded and nothing is
  listed;
- the filter is not `<Module>[/<Area>[/<name>]]`, or the `--results` directory does not exist.

No file larger than 16 MiB is read; such a document is unreadable, such a list is an error, and
such a probe source fails its probe.

A diagnostic names a holdout path only down to its area, and prints a character of a file name
that is not printable (a newline, an escape) spelled out, on one line.

## Entries that are not regular files

Where the comparator expects a file it reads a regular file and nothing else. A symbolic link
(dangling or not, wherever it points), a directory, a FIFO, a socket, and a device are never
opened, followed, or waited for, and so is a file below a directory of the tree that is a symbolic
link. What it then does depends on what the entry stands for:

| Entry | Outcome |
|---|---|
| A probe source (`.swift` below a probe tree) | the tree cannot be judged, exit code 2 |
| A golden, or a directory on the way to it below `conformance/goldens` | that probe is `FAIL` (not `NO_GOLDEN`: something is there, and it is not a golden) |
| A Linux result, or a directory on the way to it below the results directory | that probe is `FAIL` |
| `quarantine.txt`, a list of passing probes, `STATUS.json` | the tree cannot be judged, exit code 2, and nothing is written through it |

The results directory itself is the one place a symbolic link may stand: `--results` and
`.build/conform/results` name a location, and what they resolve to must be a directory. Everything
below it follows the table.

A name that differs only in letter case from the file name of a golden or a result, or from a
directory on the way to it below `conformance/goldens` or the results directory (`<name>.JSON`,
`<NAME>.json`, `conformance/goldens/<module>`, `<results>/_Holdout`), is such an entry whatever
kind it is and whether or not the exact name is there too: it is never opened, and every probe
whose golden or result is looked up through that name is `FAIL`, not `NO_GOLDEN` and not `PASS`.

## Documents

A golden and a Linux result are both the result document ProbeKit writes:

```json
{
  "probe": "Combine/Operators/map_basic",
  "schema": 1,
  "source_sha256": "0000000000000000000000000000000000000000000000000000000000000000",
  "records": [
    {"key": "values", "kind": "value", "value": [2, 4, 6]},
    {"key": "tree", "kind": "snapshot", "value": {"class": "UIView", "frame": [0.0, 0.0, 320.0, 480.0]}}
  ],
  "screenshots": []
}
```

(`source_sha256` stands for the hash of the probe source here, and a node has more members.)

The host that runs a probe may add:

- `"status"`: absent or `"ok"` for a run that finished; `"trap"` with `"trap": "<API name>"` when
  `nashiUnimplemented` stopped the probe on Linux, in which case no records are needed. Any other
  status (a crash, a timeout) is a failure, and so is a trap without the name. A golden has status
  `"ok"` or none.
- The Linux runner records `"status": "build_error"` with a nonempty `"detail"` when the probe
  could not compile. The report displays the diagnostic, including its line breaks, even if
  the public probe has no current golden. The verdict in that case remains `NO_GOLDEN`.
  The runner keeps any diagnostic that may name a holdout probe in its protected files and
  records the area and report path in public results (ProbeKit/Linux/README.md).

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
and a missing kind is `value`. Nothing is inferred from key names outside a snapshot.
`conformance/ProbeKit/README.md` describes how to select a kind with the recording APIs.

| `kind` | Value | Rule |
|---|---|---|
| `value` | any JSON | Exact; two floating-point numbers may differ by 1e-6, or by 1e-6 of the golden |
| `geometry` | any JSON | Every number within one pixel, 1/scale pt |
| `color` | any JSON, components in 0...1 | Every number within 1/255 |
| `sample` | any JSON, components in 0...1 | Every number within 2/255 |

Records that hold pixels decoded from a JPEG have one tolerance of their own (below).
| `text` | object with `"lines"` | See below |
| `snapshot` | a node or an array of nodes | See below |

A `geometry` or `snapshot` record may carry `"scale"`, which is 1, 2, or 3 and must be the same on
both sides. Without it one pixel is 1/3 pt, the smallest pixel of any iOS device, so the default can
only be too strict.

The limits are those of the §7.3 table exactly (1/3, 1/255, 2/255 as fractions, not rounded). Recorded
values are rounded to 6 decimal places (§7.1), and the limits are not widened for that: two recorded
values pass only if their own difference is within the limit.

### Pixels of a JPEG

Decoders round differently, so a field that holds pixels decoded from a JPEG may differ by 2 steps
of a byte: a whole number in 0...255 by 2, any other number by 2/255 (PROMPT.md §7.3, ADR-0303,
ADR-0304). 2 steps and 2/255 pass; 3 fail. It applies to every number of the `value`, `color` and
`sample` records below and to nothing else: not to their envelope, to other records of the same
probe, or to strings, booleans, shapes and lengths. So a size, stride, alpha kind, orientation or
color space recorded in a field of its own stays exact.

Which records count is decided from the probe's id and source, the same way for public and holdout
probes (`compare.jpeg_fields`), from what the source does (ADR-0308). `tools/jpeg-flow` follows the
pixels of the probe from the file they are decoded from to each `record` call (its README says what
it follows): a key counts when every value it records holds pixels read after decoding a JPEG and
nothing else, whatever the key. So a record that may hold pixels of another picture, pixels of a
PNG that was never a JPEG, or any number beside the pixels (a size, a stride, a kind) is exact.

A key that the tool finds in no record of the source is left to the rule on the source's pictures
alone (`compare.literal_jpeg_fields`):

| Probe | Record keys |
|---|---|
| The source gives a JPEG as `base64Encoded: "/9j/…` and can have no other picture or pixels (below) | `{image,thumbnail,partial,retained,complete}_{provider,drawn}`, `frame_<n>_{provider,drawn}`, `image_rows`, `rows`, `factor_<n>_rows` |
| `ImageIO/ImageDestination/jpeg_to_png_…`, which encodes its own JPEG and records it written as a PNG | `frame_<n>_{provider,drawn}` |

There a record does not say which picture it comes from, so one of these anywhere in the source
leaves the probe without such a key:

- `base64Encoded:` followed by anything but a JPEG literal, or a base64 string of a PNG, GIF, WebP,
  TIFF or BMP;
- 12 or more numbers in a row, separated by commas (a picture or pixels as a list), or `.utf8`;
- an image of the probe's own pixels or drawing: `makeImage`, `bitsPerPixel:`, a data provider,
  `UIGraphics…`, `ImageRenderer`, `CIImage`, `CIContext`, or a `fill`, `stroke`, `drawPath`,
  gradient or `clear` call;
- a picture from elsewhere: `named:`, `systemName`, `contentsOf`, `Bundle`.

#### What the rule on the source's doing added

On the public goldens of 2026-12-23, records of the `value`, `color` and `sample` kinds that the
rule on the source's pictures left exact and that now have the tolerance:

| Area | Records | Probes |
|---|---|---|
| `ImageIO/ImageDestination` | 179 | 174 |
| `ImageIO/ImageSource` | 5 | 3 |
| `UIKit/UIGraphicsImageRenderer` | 6 | 1 |
| `UIKit/UIImage` | 39 | 23 |

No record lost it.

#### The measurement

2026-12-22, on x86_64 with the target toolchain's libjpeg-turbo and its default inverse transform
and chroma upsampling, asked for gray, CMYK or RGBA samples, in a build that did not land: without
`nashi_jpeg_dct`, `nashi_jpeg_block`, `nashi_jpeg_basis` and `nashi_jpeg_channel` of
`Sources/ImageIO/Codecs/shim.h`. Counted are the public goldens' numbers in the records above, CMYK
probes apart, by their difference from the goldens in steps of 1/255. Full size is factor 1 or no
factor (thumbnails included); reduced is a subsample factor of 2 or more.

| Difference | Full size, bytes | Full size, components | Reduced, bytes | Reduced, components |
|---|---|---|---|---|
| 0 | 41069 | 848 | 6284 | 108 |
| 1 | 2732 | 120 | 1832 | 12 |
| 2 | 131 | 0 | 735 | 2 |
| 3 | 0 | 0 | 728 | 2 |
| 4 | 0 | 0 | 355 | 1 |
| 5 | 0 | 0 | 296 | 1 |
| 6 | 0 | 0 | 97 | 1 |
| 7 | 0 | 0 | 120 | 0 |
| 8 | 0 | 0 | 193 | 1 |
| 10 | 0 | 0 | 204 | 0 |
| 11 to 21 | 0 | 0 | 228 | 0 |

The tolerance is the largest difference at full size. The reduced cases beyond it are more than
rounding and are named in `docs/known-gaps/ImageIO/ImageSource.md`.

### Text measurement

`{"lines": [{"range": [location, length], "width": w, "height": h}, ...], "width": w, "height": h}`

- With the test fonts: everything is compared as a `value`, except that numbers under a key named
  `width`, `height`, or `size` may differ by 0.5 pt. So the number of lines and the ranges are exact.
- For a probe whose area is `SystemFont` (`<Module>/SystemFont/...`): the number of lines must match
  and the lines themselves are not compared; numbers under `width`, `height`, `size` outside `lines`
  may differ by the larger of 5% of the golden and 2 pt; everything else is compared as a `value`.
  Only `text` records are loosened under `SystemFont/`.

### Snapshots

The recorded node fields and their representations are defined in schema 1 in
`conformance/ProbeKit/README.md` ("Snapshot node").

A node is an object with a string `class` and optionally `children` (an array of nodes). All other
fields are compared as a `value`, except, at any depth inside the node:

- numbers under `frame`, `bounds`, `position`, `rootFrame`: one pixel;
- numbers under `color` or a key ending in `Color`: 1/255.

Nodes whose `class` is `"<private>"` are not compared and need not exist on both sides. In every
child list a private node is replaced by its own children (repeatedly), and the resulting lists of
public nodes are compared in order. A public node that had a private node between itself and the
node it is compared under is compared by `rootFrame` (the window frame, or root frame for a
detached hierarchy, which it must then carry) instead of `frame`, and its `layer.position` is not compared.
Elsewhere `rootFrame` is ignored.

The comparison of an app's tree (`tools/app-scenario`) differs from that of a probe snapshot in
five ways.

- Labels (ADR-0275): for paired `UILabel` nodes carrying `text`, `frame`, `bounds`, `rootFrame`,
  `layer.bounds` and `accessibility.frame` have a per-component limit of max(5% of the absolute
  recorded component, 2 points). Integer and decimal spellings of these coordinates are treated
  as numbers. The text string and point size must match exactly. The usual rules apply to the
  remaining fields and to all other nodes.
- Behind a text field's text (ADR-0275): a text field is a node of class `UITextField` or
  `UISearchTextField`, or one whose `accessibility.traits` hold `searchField` (1024); a `<private>`
  node can be one. Its text is its `accessibility.value`, a non-empty string that differs from its
  `accessibility.label` (an empty field may repeat its placeholder as both). For paired nodes below
  a text field with the same text on both sides, the x of `rootFrame` alone may differ by at most
  max(5% of the recorded x's distance from the start of the text, 2 points). The text starts, in the
  recording, at the left edge of the field's child that holds the node, or at the field's left edge
  for a child of the field itself. A node below a nested text field answers to that field alone.
  Its `y`, width, height and `frame`, the structure, the field itself, a `UILabel` carrying `text`
  (the rule above) and every node outside a text field keep their rules.
- Visibility under dropped views: each pair of public nodes also has, on each side, the product of
  `alpha` (0 where `isHidden`) over the `<private>` nodes between the node and its nearest public
  ancestor (1 if there is none). The two products are judged as `alpha` is, and a difference names
  the node and both. A non-finite `alpha` enters the product by IEEE 754 arithmetic and the two
  products then match only if both are the same of `NaN`, `+Infinity` and `-Infinity`. A
  `<private>` node without a boolean `isHidden` and an `alpha` is malformed.
- Unequal child lists: where class sequences differ, the replay reports the two sequences and the
  first index at which they differ with its two classes, and compares the leading children whose
  classes agree. The root lists are treated so only when their lengths differ. Probe snapshots
  compare equal-length lists pair by pair and compare no child of unequal-length lists.
- Every difference is listed. A probe's comparison against its golden lists the first 20.

## Results

Decided in this order: `QUARANTINED` (listed in either quarantine list); `NO_GOLDEN` (no golden, or one
of another version of the probe source); `FAIL` (the golden or the probe source is unreadable or
malformed, or a name on the golden's path has another spelling beside it or in its place, which
comes before `NO_GOLDEN`; there is no result, or its path has such a spelling, or it is
unreadable, malformed, or of another version of the source);
`TRAP` (the result says so; a malformed golden, or a result that is malformed as a trap, is `FAIL`
even then); `FAIL` (the run did not finish, or there is a difference); `PASS`.

### Filtered public JSON verdict, version 1

The landing repair in `harness/flows/fix.py` uses
`tools/conform --no-write --json --filter <Module>/<Area>/<name>`.
The command may print progress before the final JSON object. For one existing public probe,
the object has `mode: "plain"` and one entry in `probes` with the selected `id` and its
`result` from the list above. The top-level `ok` reports the command's judgment. A coverage
check accepts `PASS` with `ok: true` and exit 0, or `FAIL` or `TRAP` with `ok: false` and
exit 1. Any other outcome leaves the claimed coverage unverified.

## Modes

- **Plain** (`make conform`): exits 0 only if every probe judged is `PASS` or `QUARANTINED`, no listed
  probe in scope has stopped passing, and (with `--holdout`) no area's public and holdout pass rates,
  taken over the non-quarantined probes, differ by more than 10 points. A filter that matches no
  probe fails. It adds passing probes to the lists, removes quarantined ones, and never removes a
  probe that fails. It replaces the `STATUS.json` counts of the areas and sets it judged in full; the
  holdout counts of an area judged without its holdout stay as the last holdout run left them, unless
  the number of its holdout probes has changed since or that run was on the other build. Each area
  it judged in full also gets or loses its mark of the build ("STATUS.json"). `--no-write` suppresses
  all of it, and so does `--results`: results from another directory are not a record of this tree.

  Where the record is written. It consists of `conformance/STATUS.json`, both passing lists
  and both varying lists. Where git tracks at least one of them they are the record of main,
  which `tools/nightly` commits (PROMPT.md §4.2), and an ordinary plain run writes none.
  It judges and exits as otherwise, and says on
  standard error that the record was left as it is. A tree in which git tracks none of them (a
  record that only lies there untracked, a tree outside every git work tree, a machine without
  git) is written as described above. When git cannot say what is tracked the run fails with
  exit code 2.
- **`--record`**: a plain run that writes the record even where git tracks it. The nightly
  passes it with `--rebaseline` (see "Nightly record"). On its own it takes `--filter`,
  `--holdout`, `--verbose`, and `--json`
  as a plain run does and is refused with `--ratchet`, `--gate`, `--verify-judges`, `--selftest`,
  `--no-write`, and `--results`. In a tree whose record is not tracked it changes nothing.
- **`--ratchet`**: every listed probe, public and holdout, must exist and pass unless quarantined.
- **`--gate --holdout --filter <Module>/<Area>`** (PROMPT.md §4.2, §7.4): the area has at least
  one public and one holdout probe, every non-quarantined probe of it passes, its pass rates are
  within 10 points by the overfit rule below, and the ratchet holds over the whole tree. A set whose probes are all
  quarantined verifies nothing and has no pass rate to compare, so it closes the gate too.
- **The overfit rule** (PROMPT.md §7.4, ADR-0339), in every run that judges both sets: an area
  fails when its public and holdout pass rates over the judged probes differ by more than 10
  points both as they are and without the public probes that do not pass and that the area's
  gaps are named by. Those are the probes an entry of `docs/known-gaps/<Module>/<Area>.md`, or
  an entry of `docs/known-gaps.md` for the area, names, read from the tree that is judged; what
  is an entry is `judge.gap_entries`, which `probe-repairs.py` uses too. An area with no judged
  public probe left is judged by the first difference alone. A gaps file that is not a regular
  UTF-8 file, or that has another spelling in another case, ends with exit code 2 a run that
  judges an area with a judged probe in each set. Nothing printed says which difference
  decided; a landing writes that to a sealed record (`harness/check-signature.md`, "Sealed overfit records").
- **`--gate --holdout --baseline --filter <Module>/<Area>`** (PROMPT.md §7.6): the gate
  of an area whose module has no target in `Package.swift` or in the Nashi target build
  inventory (`harness/target_modules.py`). It differs from the gate above in one condition: instead of
  "every non-quarantined probe passes", every non-quarantined probe must have a golden and a
  Linux result. `FAIL` and `TRAP` do not close it when both documents are there, are well-formed,
  and are of this version of the probe source (a run that did not build, crashed, or timed out
  has such a result); `NO_GOLDEN` closes it, and so does a `FAIL` that stands for a golden or a
  Linux result that is missing or unusable. The probe in each set, the 10 points, the ratchet,
  and the set that is all quarantined are as above. The request is refused with exit code 2, before
  anything is built or judged, when `Package.swift` has a target of any kind named `<Module>`,
  when the Nashi target inventory names the module,
  when there is no `Package.swift` or it is not a regular file, or when its targets cannot be
  read. They are read by `swift package dump-package`, never from the text of the manifest.
  `--baseline` without `--gate --holdout` is refused too. A probe that fails behind an open
  baseline gate is not made to pass by it: a plain run records it in `STATUS.json` as `fail` or
  `trap` and leaves it out of the lists of passing probes, and the ratchet holds the ones listed.

- A listed holdout probe whose source has moved to the public tree satisfies the ratchet only
  if its public source matches the last committed holdout source byte for byte and the public
  comparison passes with a golden of that source. A standalone tree without git history needs
  the original holdout golden's source hash as evidence. A record adds the verified id to the
  public passing list before removing it from the holdout list. Read-only runs change neither
  list. Until the transfer is recorded, diagnostics of the transition name only the area.

- **`--goldens`**: exits 0 only if every probe of both sets that neither quarantine list holds has a
  golden it can be judged by: it is not `NO_GOLDEN`, and not a `FAIL` that stands for a golden or a
  source that is unreadable or malformed ("Results"). `make check` runs it whatever the change
  reaches, since a probe without a golden is judged by nothing. It prints each public probe without
  one, the holdout's by area and count only, and exits 1; 2 when the tree cannot be judged. It
  builds nothing, looks at no Linux result, writes nothing, and takes no other option than
  `--root`.

- **`--discard <Module>/<Area>/<name>`** (PROMPT.md §2.3 item 3, ADR-0108 and ADR-0109)
  applies to both sets. Always discard a quarantined probe. It is never edited in place.
  Ask again under a new name if needed. It is the only thing that takes a line out of `quarantine.txt`.
  (`--move-quarantine` moves a line to the holdout's list and the probe stays quarantined.)
  Repair an unquarantined probe that did not build in place. For one that crashed or timed out,
  repair it in place or discard it if all these checks pass.

  - No outstanding oracle request names the probe or its area.
  - The last cached answer for the current source was a crash or timeout
    (`oracle/README.md`, “Cache”). No answer, answers only for older sources, a build error
    and any other last status each prevent deletion.
  - Neither set holds a golden or a passing line for the id, and neither ever did in the
    history of the branch and main. Both histories must be readable and complete.

  A current passing line or anything at the golden path in either set, even another spelling
  differing only in case or a golden of an older source, also prevents a quarantine discard.
  A refusal exits 2 and leaves the tree and cache unchanged. The command never prints the id.
  It has `harness/oracle-daemon --forget <id>` of the root worktree remove every entry the
  oracle cache holds for the id (with `--if-ended <source-sha256>` outside quarantine), removes
  the source and any area and module directories that empties, then removes the quarantine line
  if present, leaving every other byte of the list as it is. A failure during removal exits 5.
  The quarantine line goes last so an interrupted quarantine discard can resume even after the
  source is gone. The command builds, runs and judges nothing. Only the tests supply `--root`
  with `--oracle-daemon`. Either without the other is refused. `STATUS.json` counts the probe
  until the next recorded run replaces the counts of its area. A line of `quarantine.txt` whose
  probe has no source adds no probe to any count. The modes and the verification of the judges
  count the probes that exist.

- **`--move-quarantine`**: moves each line of `conformance/quarantine.txt` whose id is a holdout
  probe's, as an oracle that wrote every quarantine line there left them, to
  `conformance/goldens/_holdout/quarantine.txt`, where the oracle writes the line of a holdout
  probe (PROMPT.md §7.4): the line is appended there as it is, unless that list has the id already,
  and then leaves the public list, whose other bytes stay as they are. The holdout's list is
  written first, so a move that stopped half-way leaves the id in both lists, which no mode
  judges, and running the command again carries it on. It prints how many lines moved and never
  an id, exits 0 when that is done or nothing is to be moved and 2, writing nothing, when the tree
  or a list cannot be used, takes no other option than `--root`, and builds, runs, and judges
  nothing.

- **`--retract-chance-passes --holdout --adr <n>`** (ADR-0056 (b)): the former merge queue's
  retraction of chance passes. A listed probe that is not `PASS` in a run of
  every probe under the pinned hash seed is retracted only if its area is not in
  `conformance/TARGET_AREAS.txt` (on main or in the tree), the tree changes nothing under
  `Sources/`, `conformance/probes/`, `conformance/holdout/`, `conformance/goldens/`, or
  `toolchain/`, nor `conformance/quarantine.txt`, against its merge base with main, it has one
  result in three pinned runs, and up to 30 runs of its area with the seed not pinned show it both
  `PASS` and not `PASS`. Otherwise it exits 1 naming the probe (a holdout one by area) and writes
  nothing. It writes the lists and the counts of those areas in `STATUS.json`; the rules are in
  `retract.py`. Its runs with the seed not pinned are made by `chance_runs`, which
  `tools/seed-sweep` uses too.

- **`tools/seed-sweep [--runs <n>] [--timeout <seconds>]`** (ADR-0056 (e); `sweep.py`): not a
  mode of `tools/conform` and no part of the gate (neither `make check` nor
  `harness/merge-request` runs it). It runs both sets of every area of
  `conformance/TARGET_AREAS.txt` once under the pinned hash seed, `<n>` times (default 10) under
  a random one, and once pinned again, judges each run without writing, and prints
  `SEED-SENSITIVE <id>` for a probe whose pinned runs agree and some random-seed run differs from
  them (a pass under the pinned seed alone among them) and `UNSTEADY <id>` for one whose pinned
  runs disagree, a cause other than the seed. Of the holdout it prints the area and a count;
  the full account is `seed-sweep.txt` below the sealed directory. Exits 0 when no probe is
  reported, 1 when one is.

`--ratchet` and `--gate` write nothing, whatever git tracks. Holdout probes are
never named and their differences never printed, in reports and in diagnostics alike; only counts
and area names are.

## Nightly record

`tools/nightly` runs `tools/conform --holdout --record --rebaseline --json` in a fresh
worktree at main's tip. With `--confirm <Module>/<Area>[,...]` it forwards the same option
to the comparator. The runner builds the named areas' public and holdout probes and launches
them five times from the same compiled hosts. A scoped confirmation preserves the recorded
counts and passing lines of other areas and leaves the full nightly's schedule and tag alone.

The full nightly runs the areas outside `TARGET_AREAS.txt` twice more. It reruns
target areas with a listed failure or a varying probe once. All observations pin the hash seed
and reuse no result session. The first observation supplies the ordinary report, exit code and
`STATUS.json`, including the counts of varying probes.

In either mode, a listed probe with both a pass and a failure (FAIL or TRAP) leaves the
passing list and receives an entry in the corresponding varying list (ADR-0164). A listed
probe with no pass in any observation stays listed and is reported as regressed. A varying
probe returns to the passing list only after passing every observation in a later confirmation
or full nightly of its area. An ordinary run still judges it and cannot restore its passing
line. A new probe must pass every observation to earn a passing line. Quarantined probes
leave the passing lists without a regression. A missing or stale golden counts as
`NO_GOLDEN` and earns no pass. A runner failure or unusable input to a required comparison
stops the record before any list is changed. The holdout's varying entries are sealed and
public diagnostics identify holdout variation by area only.

Version 1 of the `nightly` object in the comparator's JSON report has integer `version`
equal to 1 and two sorted arrays of distinct area names, `regressed` and `varying`.
The nightly's JSON line calls those arrays `areas` and `varying`, respectively.
In confirmation mode both reports also include `taken_off`, a sorted array of distinct
public probe IDs and holdout area names for entries moved from passing to varying.
The dispatcher uses this array in its confirmation-ended event. The comparator records
varying areas in the [observation ledger](../../harness/failure-origin.md#probe-observations-version-1).
An area can appear in both for different probes. Only `areas` determines whether the
nightly queues a regression for probes. `test_nightly.py` exercises both commands.

The full nightly runs the three [lints with fresh findings](../../harness/preland-lints.md#kept-lint-findings-version-1).
A nonzero status adds the command to the regression line, keeps the nightly-good tag in place,
and gives the JSON line status `regressed`. `license_check` gives the failing license check's
status. `lint_checks` maps the other failed commands to their statuses. The nightly keeps the
commands' diagnostic text out of its output and record.

The nightly installs the record with
`harness/commit-main --from-nightly <worktree> [--regression <line>] <path>... -m <message>`.
Under the main commit lock, the installer requires a clean root and a measured worktree
HEAD that is an ancestor of main. It copies requested record files only if their paths
have the same contents and mode at both commits. The path list also includes `README.md`
to regenerate its status block on main after installing the record. After recording the
public passing list, the nightly also generates `docs/api-coverage.md` using the pinned
app tally (see `tools/api-usage/README.md`) and installs it as part of the record. The
nightly JSON result includes `api_coverage` (`written` or `failed`). If report generation
fails, the nightly diagnoses the failure on standard error and installs the probe record
without the report, preserving any previous report. When a regression
line is supplied, the path list includes `BACKLOG.md`. The installer removes lines with
the same regression prefix, through the ` -- ` separator, and inserts the supplied line
before the first item in main's backlog. The commit message identifies the measured
commit, and a clean full run tags that commit with `nightly-good`.

A judge that gives no record (`tools/conform` ends with another status than 0 or 1, or with no
valid report) ends the nightly with status 1 and, in place of the line above, the JSON line
`{"status": "failed", "item": <id>, "reason": <text>}`, which `harness/flows/nightly.py` returns
whole. `reason` gives the status, then the last line of the judge's standard error that begins
`conform: ` (the sentence that names the cause), then what follows it (the first failing build or
the judge's other output), each of the two cut at its end after 4096 characters and marked
` [...]`. When a Python traceback follows that line, what follows keeps its first and its last
4096 characters, with `[...]` between them, so that the exception is kept. Without such a line it gives the last 4096 characters of the standard error. Nothing
is installed, and the nightly's worktree is removed.

## STATUS.json

`STATUS.json` holds, per module and area, the counts of each set. `total` and the counts of a module
are the public probes, which is what `tools/readme-status` shows; the holdout is counted apart in
`holdout_total` and in each module's `holdout`. Counts are an object with `total` and one member
per result in lowercase; an area has `public`, `holdout`, or both, and a set without probes in an
area has no member. The file is written with one space of indentation, keys sorted, and a final
newline. After a run with `--holdout` over a tree with one passing public probe and one passing
holdout probe in `Combine/Operators`:

```json
{
 "holdout_total": {"fail": 0, "no_golden": 0, "pass": 1, "quarantined": 0, "total": 1, "trap": 0},
 "modules": {
  "Combine": {
   "areas": {
    "Operators": {
     "holdout": {"fail": 0, "no_golden": 0, "pass": 1, "quarantined": 0, "total": 1, "trap": 0},
     "public": {"fail": 0, "no_golden": 0, "pass": 1, "quarantined": 0, "total": 1, "trap": 0}
    }
   },
   "fail": 0,
   "holdout": {"fail": 0, "no_golden": 0, "pass": 1, "quarantined": 0, "total": 1, "trap": 0},
   "no_golden": 0,
   "pass": 1,
   "quarantined": 0,
   "total": 1,
   "trap": 0
  }
 },
 "total": {"fail": 0, "no_golden": 0, "pass": 1, "quarantined": 0, "total": 1, "trap": 0}
}
```

The build of an area. An area whose counts were obtained on the build for the Nashi target
(`conformance/TARGET_AREAS.txt`, PROMPT.md §6.3; the docstring of `tools/conform`,
"Target areas") has, beside its sets, the member `"build": "target"`. An area whose counts were
obtained on the official toolchain's build has no such member, and that is the only way it is
written: `"build"` with any other value is not what the comparator writes. No module and no total
has the member; their counts add up areas of both builds. In the example above, had the run judged
`Combine/Operators` on the target, the area would be

```
"Operators": {"build": "target", "holdout": {...}, "public": {...}}
```

A run that writes sets the mark for exactly the areas it judged in full whose results the runner
of the target wrote in that very run, and takes it from every other area it judged in full; an
area it did not judge in full (one outside the filter, or under a filter that names a probe) keeps
its counts and its mark. A run for which no runner ran (`--root`) has no area of the target, so
the areas it judges in full lose the mark: nothing says which build wrote the results it read.
The holdout counts that an area keeps from its last holdout run are dropped when the mark of the
area changes, since they were obtained on the other build. A reader that takes the counts alone
(`tools/readme-status`) reads the file as before.

Exit codes: 0 everything judged passes, 1 something does not, 2 the request or the tree is unusable.
`--discard` exits 0 when the probe is discarded, 2 when it is refused, and 5 when it stopped half-way.

## One reading

A run of `tools/conform` reads a probe source, a golden, a result, and the names in a directory
once, however often it judges them. Until cycle 48 it did not: the ratchet of `make check` judged
the tree once, and the verification of the judges (`conformance/verification/README.md`) then
judged all of it another 33 times, 13 times in the process itself and 20 times by starting
`tools/conform` anew, and for every one of the documents of a probe each of them listed the three
directories on the way to it again, to look for another spelling of a name: for an area with
500 probes the directory of its goldens and that of its results were each listed 500 times in
one pass.

What is kept (`judge.Reading`, in memory, for the life of the process):

- the bytes of a file `read_bytes` read, and the names in a directory `other_spelling` listed,
  each with the stamp of the entry they were read from: device, inode, size, modification time,
  and change time, taken from the open entry before its content was read;
- nothing else: a document is parsed, a source hashed, and every probe compared and judged each
  time, by the same code as before, so what is judged does not depend on what was kept.

What is kept is checked against the tree every time it is asked for: the entry is looked up
again (`lstat`, as before, with every directory on the way to it), and the bytes or names are
taken only while its stamp is the one kept. A file that was written again, replaced, removed, or
whose place a symbolic link, a FIFO, or a directory took is read again or reported exactly as it
was before; a directory in which an entry appeared, left, or was renamed is listed again.

Two changes within one tick of the file system's clock would leave the stamp of a file of the
same size as it was. So an entry is kept only when its last change lies at least two seconds
(`SETTLED_NS`) before the reading: a change made after the reading then carries a later time,
for any file system whose times are no coarser than that. An entry that is younger, or dated
after the reading, is read every time, which is what the comparator's own tests see, since they
judge what they have just written. This rests on the times of the files being those of this
machine's clock and on a file being changed by writing or replacing it; the conformance tree and
`.build/` are on a local disk. At most 512 MiB of bytes are kept (`KEPT_BYTES`); beyond that
files are read every time.

The verification of the judges still runs `tools/conform` with the arguments it names for every
break. While `tools/conform` verifies (`--ratchet` after its own run, `--verify-judges`), that
command is not started as a new interpreter: it is the command's `main` with those arguments in
a child forked from the process that has read the tree (`forked` in `tools/conform`), which so
starts with everything that was read and reads only what the break wrote. The verification gets
the child's exit code, its standard output, and its standard error as it got them from a process
started anew, and makes the same checks of them; a child that raises ends with a traceback and
status 1, one that a signal ends is reported with that signal, and one that outlives the time the
verification allows is killed. A command that is not `tools/conform` itself (the stand-ins of the
verification's tests) is started as before. What a child reads is not handed back: the nine
commands on the copy of the tree that part (c) makes each read that copy.

Nothing of what is judged has changed: the same probes, results, tolerances, ratchet, and
`VERIFY` lines. `test_reading.py` holds this: for one tree with every result in both sets, every
mode prints the same lines and exits with the same code with nothing kept and every command
started anew, and with one reading and forked commands; and a file or directory that changes in
any of the ways above is seen. On the repository itself the lines of `tools/conform --ratchet`
before and after are the same but for the counts of the comparator's own tests.

Times of `tools/conform --ratchet` on the tree of cycle 49 (15,537 public and 3,920 holdout
probes), in seconds, measured around the functions of one run before and one run after:

| Part | Before | After |
|---|---|---|
| The ratchet: the first pass over the tree | 9.8 | 2.8 |
| The verification of the judges | 321.9 | 84.6 |
| of it (a) | 4.9 | 0.8 |
| of it (b): 12 passes in the process, 11 commands, and the broken results written 11 times | 233.3 | 62.3 |
| of it (c): the copy of the tree and 9 commands on it | 82.3 | 20.6 |
| One pass in the process, of the 12 | 9.0 to 9.7 | 1.2 to 2.7 |
| One command, of the 20 | 8.6 to 9.8 | 1.6 to 2.8 |

Before, a pass took the same 9 to 10 seconds whether the process made it again or a new one
did, most of them in listing directories. What is left of a pass is the looking up of every
entry, the parsing, and the comparison.

The rest of a run is not touched by this. In the run before it took 400.8 seconds for the
judges' own tests, 111.8 for the fuzzers' tests and self-checks, 1,314.2 for the build and the
run of the probes, and 45.3 for the regression cases: 2,203.8 seconds in all, alone on the
machine. In the build and the run of the probes (1,427.0 seconds in the run after) the runner
waits for tools/build (39 builds, 1,339 seconds) and for the host (86 seconds of launches,
44 of self-checks); finding and staging the probes took 8 seconds, so nothing there reads the
tree again and again. A check that is started while another one runs in the same worktree waits
for the runner's lock all that time, as the run after did for 790 seconds.

## The comparator's own tests at once

The first step of `tools/conform --ratchet`, and all of `--selftest`, is the comparator's own
tests, those of the runner (`conformance/ProbeKit/Linux/test_*.py`) and those of the verification
(`conformance/verification/`). They build and run no probe of the tree, so they run at once: each
test module that `unittest discover` would load from those three directories (a package below one
of them as a whole) in a process of its own, under the same 2 GiB address-space cap, with
`NASHI_CONFORM_SELFTEST` set and no session of the caller's, as many at once as the CPUs
`harness/limited --limits` gives and its memory holds at that cap. What each printed is shown
whole, in the order of the serial run, and the status is that of the first module in that order
that failed, which is the status the serial run gives, since it ends at that directory. A module
in which no test ran fails, named. They still all end before anything of the tree is built: while
they fail nothing is built, run, or judged. `NASHI_CONFORM_SERIAL` set to anything but the empty
string runs them one directory after another, as before; the tests themselves run with it set, so
that a test that replaces `subprocess.run` sees the serial run unless it asks for the other
(`test_conform.py`, `SelftestAtOnce`).

Times of the full `make check FULL=1` by step in shard-1 on main `3b036322` (x86_64, 32
threads), each step run alone in the Makefile's order, on 2026-12-07 while the other shards built,
in seconds: the lints 112 and the first build of the package 470; the Python suites of the
Makefile 1,006 (`toolchain/tests/test_build.py` 375, `oracle/OracleHost/pytests/test_run.py` 281,
`harness/tests/test_workflow_merge.py` 151, `harness/tests/test_merge_request.py` 120, the other six
79); the package's suites (`conformance/ProbeKit/check-suites`) 393; then `tools/conform
--ratchet` 4,585: these tests 680 (the comparator's 299, the runner's 314, the verification's 55),
the fuzzers' tests and self-checks 80, the probes of the official toolchain's build 3,269 (38
parts; 188 builds of the daemon, 2,865 seconds, of which the 38 that succeeded 2,283 and 150 that
failed and left out 729 probes 582; staging, self-checks and hosts 404), those of the target's
build 330 (4 parts), the judging and the verification 190, the regression cases 55: about 6,570
in all. These tests at once took 116 seconds in place of 680, the same 811 tests passing. Run
again alone in shard-1 on 2026-12-07 with the load near 0, `tools/conform --selftest` took 113
seconds with a peak of 1,536 MiB summed over its processes at once, and 677 seconds with a peak
of 819 MiB with `NASHI_CONFORM_SERIAL=1` (the resident memory of the process tree, sampled every
0.2 seconds).

The probes of both builds are built and run at once (`conformance/ProbeKit/Linux/README.md`,
"At once"): the parts of a run, at most 4 at once, each in a slot of its own with a build of its
stage alone (`tools/build`, "Builds of stages"), which shares the limits of
`harness/limited` with the others, and the runs of the toolchain's build and of the target's in
one pool, after one build of the worktree that makes the steps for the target once. The
verdicts, both lists, `STATUS.json` and the probes left out are those of the serial run, which
`NASHI_CONFORM_SERIAL` keeps and `tools/conform --same-as-serial` compares with the run at once.
On main `878b6119` with this change, in shard-3 on 2026-12-07 while the other shards built, it
found the same verdict of all 23,505 probes of both sets, the same record and the same probes
left out; the list of probes that do not compile was as the run before had left it, so no build
failed. By step, serially: the toolchain's 38 parts 1,381 seconds (38 builds 1,130, self-checks
and launches 242), the target's 4 parts 224 (builds 147, the rest 76), 1,631 in all; at once:
348 in all, the build of the worktree 18, the toolchain's parts 327 and the target's 82 beside
them (builds summed over the parts 784 and 74, self-checks and launches 235 and 77). The peak of
the resident memory of the worktree's processes, sampled every second, was 7,817 MiB serially and
5,536 MiB at once. A part's probes stay in one host process: its launches are seconds of it.
On 2026-12-07 in shard-3, the full `make check` of this change passed in 2,029 seconds (the
toolchain's 38 parts 346 seconds at once, the target's 4 parts 92), and then `tools/conform
--ratchet` passed three times in a row, 758, 769 and 740 seconds, each "ratchet ok" of the 22,190
probes listed, while other shards' builds ran at every sample taken every 30 seconds.
The Python suites of the Makefile at once are another unit's (`M4/python-suites-at-once`).

## Optional libraries

Each area listed in `conformance/OPTIONAL_LIBRARIES.txt` requires the named library for
both sets of probes. The build record determines availability before any probe is
staged. When the library is present, normal verdicts and the ratchet apply, including
failures and traps. When it is absent, neither set of the area is built or run.
The report gives the area's name, the library and the public count in `optional_skips`.
Omitted probes have no verdict or pass rate, do not participate in the ratchet or
overfit rule, and retain their previous status and list entries during recording,
including nightly recording. An omitted area supplies no evidence to open a merge
gate. Offline judging only excuses an area when the supplied results carry the
build record described in [Optional codecs](../../docs/spec/toolchain/optional-codecs.md).

## Not here yet

- The comparator reads Linux results; it does not build or run probes. The Linux probe runner must
  write fresh results before a verdict means anything, and a probe without a result is `FAIL`.
- `conformance/regressions/` (§7.7) is not judged; its format arrives with the fuzzers.
- There is no per-directory tolerance override; loosening one needs an ADR (§7.3) and a change here.
- The judge cannot tell a tree whose `STATUS.json` and lists of passing probes were all removed from
  one that was never judged; the hooks keep tool calls from those files (PROMPT.md §2.3a).
