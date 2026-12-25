<!-- SPDX-License-Identifier: Apache-2.0 -->
# The first build of a fresh worktree

PROMPT.md §4.8, ADR-0357, ADR-0358. The code is `harness/first_build.py`;
`harness/tests/test_first_build.py` compares what a copied build does with what a
full build does, and what the real steps of the frameworks' units make at two paths.

## The kept build

`harness/state/first-build/` of the root checkout holds one build:

- `manifest.json`, version 1: `{"version": 1, "origin": <worktree it was made in>,
  "commit": <commit of main>, "toolchain": <digest>, "files": {<path>: <entry>}}`.
  A path is below `.build/nashi-target`. An entry is
  `{"sha256": <digest>, "mode": <permissions>}`, `{"link": <target>}` or
  `{"dir": true}`. The toolchain digest is that of the tools of a unit's inputs
  without the files of the repository ([target-reuse.md](target-reuse.md)).
- `files/<path>`, each regular file.

It holds the outputs of the units and their records, what a link of an output
points at beside them (the objc4 runtime), and the `.nashi-*` file by which a
build script knows its own directory. It holds no `.swiftsourceinfo`, no final
`flags.json`, no `all-made`, and nothing of a probe run: no stage, no probe, no
result, and neither ProbeKit nor the probe host, which every build makes anew.
The package's build is not kept either (ADR-0358).

## Keeping

`harness/land`, after the fast-forward, when the build it saw succeed is that of
main's new commit, runs `tools/build --keep-first-build <when the landing began>`
in the item's worktree, under the lock of main. It keeps only if every unit has
its record and outputs whole, `all-made` is there, and every record was written
since the landing began: a build of a worker, or one of a Work step's kind, which
keeps units, is never kept. A file other than `flags.json` and the symbol graphs
that holds the worktree's path keeps nothing. The new build is written beside the
old one and renamed into place. Nothing of this fails a landing; its report says
what happened (`first_build`, [land-result.md](land-result.md)).

## Copying

`tools/build`, before step 2, in a worktree whose `.build/nashi-target` holds
neither units nor records, unless `NASHI_EVERY_UNIT` is set, which the checks of a landing and the nightly
set. Every file is read, compared with its digest and written anew: no link to the
kept build, hard or symbolic, is made. `flags.json` and the symbol graphs get the
worktree's path, and their records the digests of that. The copy is made in
`.build/nashi-target.first` and moved into the target when it is whole, the
records last. A probe run's `stage/`, `probes/` and `ProbeKit/` may be there
before (`tools/conform` of one area stages its probes before it builds), and stay.

Then the build goes on as after any change: `flags.json` is absent, so no
modification time decides, and each unit's record is compared with digests of the
worktree's own sources.

The build is a full one, and the log says why, when no build is kept, its manifest
or a file is missing or not as named, its toolchain is another, or anything else
fails. A landing that replaces the kept build during a copy removes or changes a
file the copy has yet to read, so the digests catch it.
