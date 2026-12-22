<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics path set operations: trial of the ways to get them

How to get `union`, `intersection`, `subtracting`, `symmetricDifference`, `normalized`,
`lineIntersection` and `lineSubtracting` of `CGPath` ([PathDerived.md](PathDerived.md)). This is a
test-only experiment in `Tests/PathSetOpsTrial/`. No framework code takes part, and nothing under
`Sources/` or `ThirdParty/` changed.

## Candidates

| Candidate | Version | License, as read at the source | Members it offers |
|---|---|---|---|
| Skia path operations, built alone | branch `chrome/m149`, `9bb16a741cdbcbde46a0d4caf8ac73f4d07a89e2` | BSD-3-Clause, `LICENSE` of the checkout | the four set operations (`Op`), `normalized` (`Simplify`); no line clipping |
| Clipper2 on flattened curves, curves restored | tag `Clipper2_2.0.1`, `21ebba05db8894f0c7217ad35ea518080f324946` | BSL-1.0, `LICENSE` of the archive | all seven |
| Own code on `CGFloat` Bezier arithmetic | the prototype `OwnBackend.swift` | Apache-2.0 | all seven |
| BezierKit | tag `v0.16.5`, `99bc8ebbb569ebde33bb839fe847864aacf9bf2c` | MIT, `LICENSE` of the archive | union, intersection, subtraction, crossing removal; none takes a fill rule |
| linesweeper | crate 0.5.0 | MIT or Apache-2.0, `LICENSE-MIT` and `LICENSE-APACHE` of the crate | the four set operations with a fill rule, `normalized` as a union with nothing; no line clipping |
| flo_curves | crate 0.8.1 | Apache-2.0, `LICENSE` of the crate | add, subtract, intersect, two overlap removals; none takes a fill rule |

Where a library lacks a symmetric difference, the adapter composes it from two subtractions and a
union. Where it lacks line clipping, the probes of the two line members count as "otherwise".
flo_curves has a `path_cut`, not tried here: its source treats both arguments as outlines to
combine, not as an open line to clip.

The Rust crates bring these further crates, with the license each declares to Cargo (not read at
the source; an adoption must read them):

- linesweeper: kurbo 0.13.2, polycool 0.4.0, arrayvec 0.7.9, smallvec 1.16.7, rustc-hash 2.1.5,
  serde 1.0.230 (with its derive macro), all MIT or Apache-2.0; build-time proc-macro2, quote, syn
  (MIT or Apache-2.0) and unicode-ident (MIT or Apache-2.0, and Unicode-3.0).
- flo_curves: itertools 0.14.0, either 1.19.0, smallvec, roots 0.0.8 (BSD-2-Clause), ouroboros
  0.18.5, aliasable 0.1.3 (MIT), static_assertions, heck, yansi, and the same build-time crates and
  proc-macro2-diagnostics, the rest MIT or Apache-2.0.

Not measured: polygon-only libraries (for example i_overlay, Boost.Geometry, libtess2). Each would be
the Clipper2 approach with another engine. No exhaustive search of other curve libraries was made.

## Building and size

Measured on Linux x86_64 with g++ 13.3, the Nashi target's Swift compiler and rustc 1.100.1,
Release builds. "Bytes added" is the stripped trial executable minus the same executable with an
empty backend, linked with `--gc-sections`; it includes the adapter. "Source" counts the lines
compiled (Skia and Clipper2: implementation files only).

| Candidate | Needs to build | Source | Adapter lines | Library build | Bytes added |
|---|---|---:|---:|---:|---:|
| Skia | a C++20 compiler; 60 `.cpp` files compiled directly, without GN, Ninja or a generated config | 30684 | 113 | 7–11 s (12 jobs) | 428448 |
| Clipper2 | a C++17 compiler; `clipper.engine.cpp` and its headers | 3163 | 249 | 3–4 s | 171624 |
| Own code | nothing beyond the Swift toolchain | 394 | (in it) | 1–2 s | 143008 |
| BezierKit | the Swift toolchain; on the Nashi target also `import Glibc` for its math calls; its Objective-C and drawing files left out | 6431 | 60 | 16–32 s | 704000 |
| linesweeper | Cargo and rustc, which Nashi's build does not have; crates vendored to build offline | 11558 and the crates | 84 | 8–33 s | 740848 |
| flo_curves | the same | 19816 and the crates | 132 | 6–27 s | 740152 |

arm64 (PROMPT.md §2.2.6): this machine has no aarch64 C++ or Swift sysroot, so Skia, Clipper2,
BezierKit and the own code were **not** built for arm64. All four are plain C++ or Swift without
platform configuration in what was compiled; Skia's `SkVx.h` uses compiler vector extensions, which
an arm64 build must be checked for. Both Rust static libraries were cross-built for
`aarch64-unknown-linux-gnu`. No candidate needs the network at run time.

The Skia trial carries coordinates as `float`, as Skia does. A `CGPath` holds `CGFloat`, so results
keep about seven digits, and the 1e-9 and 1e-6 slivers of PathDerived U46 are lost.

## Method

`run.py` compiles the public probes of `CoreGraphics/PathDerived` that name one of the seven members
**unmodified** against the built Nashi `CoreGraphics` and ProbeKit. `Bridge.swift` declares the seven
methods in the probe module, which shadow the unimplemented ones, and hands the elements to one
backend. Each probe runs in its own process and `tools/comparator` judges its records.

- **Recorded elements**: the comparator passes the record. Where the golden lists elements, a
  difference in `winding` and `evenOdd` alone is also counted here (see "Found on the way").
- **Same region, other elements**: emptiness, box (relative 1e-3) and containment agree with the
  golden; for a golden with elements, its elements and the answer's fill the same sample points
  (open lines: cover the same points, and their containment is not compared, since it would be
  Nashi's own `contains` reading the candidate's elements); and for the area operations without elements, the answer also
  matches the operation applied to the operands' filled regions at those points. Points near edges
  are not sampled, so this class can miss a sliver that the box and the recorded points do not show.
- **Otherwise**: anything else, including no such operation, a reported failure and a crash.

There are 182 such probes. Seven are compile probes (`compile_CGPath_*`), which any candidate passes
once the member is declared; the counts below are of the other 175.

The adapters were given the conventions that a few goldens show, applied to every input alike: the
line back to a contour's start is left to the close; the Skia adapter runs contours against Skia's
direction, merges straight runs and calls `AsWinding` (without it, 62 instead of 66); the own code
runs contours with the inside on the left, merges straight runs and starts each contour at its
highest, then rightmost, vertex. Every candidate was also judged with all closed contours reversed;
the table takes the better direction, which was "as the adapter gives them" for each. The own code
was written after reading these goldens, so its count is not blind.

## Results

Each cell is recorded elements / same region / otherwise.

| Member (probes) | Skia | Clipper2 | Own code | BezierKit | linesweeper | flo_curves |
|---|---|---|---|---|---|---|
| `union` (32) | 18/13/1 | 23/6/3 | 12/18/2 | 4/22/6 | 1/29/2 | 1/23/8 |
| `intersection` (24) | 9/14/1 | 19/4/1 | 21/2/1 | 9/12/3 | 9/14/1 | 6/11/7 |
| `subtracting` (28) | 21/5/2 | 23/5/0 | 19/9/0 | 6/18/4 | 4/23/1 | 4/16/8 |
| `symmetricDifference` (24) | 8/9/7 | 16/8/0 | 8/16/0 | 3/19/2 | 3/21/0 | 3/14/7 |
| `normalized` (25) | 10/12/3 | 12/12/1 | 8/16/1 | 5/15/5 | 7/17/1 | 8/14/3 |
| `lineIntersection` (21) | 0/0/21 | 16/5/0 | 15/4/2 | 0/0/21 | 0/0/21 | 0/0/21 |
| `lineSubtracting` (21) | 0/0/21 | 11/7/3 | 12/4/5 | 0/0/21 | 0/0/21 | 0/0/21 |
| **All (175)** | **66/53/56** | **120/47/8** | **95/69/11** | **27/86/62** | **24/104/47** | **22/78/75** |
| the five area members (133) | 66/53/14 | 93/35/5 | 68/61/4 | 27/86/20 | 24/104/5 | 22/78/33 |

What the "otherwise" answers are:

- Every candidate: `set_union_nan` and `set_union_null` (a failure, or for linesweeper on NaN a
  panic that aborts).
- Skia, Clipper2, BezierKit, flo_curves: `set_union_infinite` (a huge finite box is recorded). The
  own code and linesweeper are not in this group.
- Clipper2, own code, Skia, BezierKit, linesweeper: `set_intersection_circles`. Two circles of radius
  100 cross at y = ±86.602540; the golden's box begins at −86.512562. The exact answer is 0.09
  off, just past the region tolerance. Apple's intersection of curves is coarser than the
  candidates'.
- `normalize_curve_quadratic`: the golden's control box is that of a cubic or flatter curve, not of
  the input quadratic; candidates that keep the quadratic differ.
- Clipper2 and own code, `lineSubtracting`: Apple answers an empty path where the other operand is
  empty or a line without area, and keeps a zero-length piece in `clip_lineSubtracting_repeat`.
- Own code, line members: it takes a line along a side as inside, where Apple takes it as outside
  (`clip_lineIntersection_side`, `clip_lineSubtracting_side` and their `extended_side` forms).
- Skia: also symmetric differences that keep two points more than recorded, and slivers lost to
  `float`. linesweeper loses the 1e-9 sliver too.
- BezierKit and flo_curves: no fill rule, so nested contours come out wrong. flo_curves also misses
  the slivers and the scaled-up operands; its adapter passes one fixed accuracy of 0.01, and other
  values were not tried.

## Recommendation

Implement the seven members as **Nashi's own `CGFloat` layer over Clipper2**, the second candidate,
unless the next step's first probes show that Apple's curve answers cannot be reached that way.

- It has the most recorded answers (120 of 175) and the fewest wrong ones (8), with no convention
  fitted beyond the closing line, and it is the only library measured on the two line members.
- It is the smallest dependency (one file, BSL-1.0, C++17), and its integer core is robust where
  the prototype's floating-point predicates are not proven to be.
- Its cost is the restoration of curves (249 lines here), which is matched geometrically with a
  tolerance. Nearly tangent or nearly coincident curves are its weak case. No probe covers them well,
  so an adoption needs a differential fuzzer against region sampling, and tags on the vertices
  (`USINGZ`) if geometric matching proves fragile. Apple's answers on curves record counts and boxes
  only for many probes, so element agreement on curves is less established than on lines.

Own code (95) is the alternative without a dependency. It is the shortest, but it was written for
this trial and its robustness on degenerate input is untested; curve coincidence is handled only
for identical curves. Skia is the choice if Apple's degenerate behavior turns out to be Skia's: its
raw contours were the recorded ones reversed for the rectangles compared, which suggests a relation,
but it answers 66, stores `float`, has no line clipping and is ten times the source of Clipper2.
BezierKit, linesweeper and flo_curves are not recommended; the Rust two would also add a toolchain.

Adoption needs an ADR, `THIRD_PARTY_NOTICES.md` and `NOTICE` entries, and a pinned `ThirdParty/clipper2/`.

## Found on the way

- For a result that is an open line, the goldens answer `contains` with false for a point on the line
  (`clip_lineIntersection_cross`, `clip_lineSubtracting_reverse`), and Nashi's
  `CGPath.contains(_:using:)` answers true. The set operations cannot pass those probes until that is
  fixed, whichever way is chosen.
- The goldens `set_union_line`, `normalize_extra` and `clip_lineSubtracting_side` show behavior that
  any implementation needs: a line leaves nothing in a union, a point inside a straight side
  is dropped, and a line along a side is outside for both line members.

## Reproducing

From a worktree after `make build`, with fresh directories. Downloads are the only network use.

```sh
trial=$(mktemp -d)
git clone --depth 1 --filter=blob:none --sparse -b chrome/m149 https://skia.googlesource.com/skia "$trial/skia"
git -C "$trial/skia" sparse-checkout set include src/core src/pathops src/base src/ports
git clone --depth 1 -b Clipper2_2.0.1 https://github.com/AngusJohnson/Clipper2 "$trial/clipper"
git clone --depth 1 -b v0.16.5 https://github.com/hfutrell/BezierKit "$trial/bezierkit"
# A Rust 1.100.1 toolchain unpacked from static.rust-lang.org into "$trial/rust".
export CARGO_HOME="$trial/cargo"
for d in linesweeper flo_curves; do
    cp -r Tests/PathSetOpsTrial/$d "$trial/fetch-$d"
    "$trial/rust/bin/cargo" fetch --manifest-path "$trial/fetch-$d/Cargo.toml"
done
python3 -I Tests/PathSetOpsTrial/run.py --work "$trial/work" --skia "$trial/skia" \
    --clipper "$trial/clipper" --bezierkit "$trial/bezierkit" --cargo "$trial/rust/bin/cargo" --verbose
```

The crate versions above the two direct dependencies are those Cargo resolved on 2026-12-22; only
linesweeper, kurbo and flo_curves are pinned in the manifests. The run takes longer than four
minutes on 32 CPUs, so under the harness it goes through `harness/long-run`.
