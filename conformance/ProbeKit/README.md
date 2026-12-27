<!-- SPDX-License-Identifier: Apache-2.0 -->
# ProbeKit

The library every probe imports (PROMPT.md §7.1). The same source is built for the iOS simulator
(Swift 6.2) and on Linux; it uses only Foundation, and UIKit where `canImport(UIKit)` holds.

ProbeKit is part of the judge. Whatever it cannot accept stops the probe with a message that starts
with `ProbeKit: `; it never records a substitute. A probe that stops gets no golden on the Mac and
fails on Linux.

The result document is a format shared with the comparator, the oracle run, and the Linux probe
runner. Its contract is `tools/comparator/README.md` ("Documents", "Record kinds", "Text
measurement", "Snapshots"), version `schema` 1. This file says which part of that contract ProbeKit
writes and how; where the two differ the contract is right and ProbeKit is wrong. An incompatible
change of the document changes the contract and raises `schema` there and `Recorder.schemaVersion`
here in the same unit of work. `Tests/` checks the document against the contract, not against what
`tools/conform` accepts.

The Linux host that runs the probes, and the runner that builds it through tools/build and
writes the result documents, are in `Linux/`; `Linux/README.md` is their contract.

ProbeKit opens, reads, and writes no file and never looks at the file system. The one place where a
recorded name becomes a file name, on the host's side, is a screenshot key, which is restricted
below so that the host never has to decide what a hidden name, a path, or two names that differ
only in letter case mean.

## Source sets

`Sources/` is one directory, which the oracle compiles whole for the simulator and `Package.swift`
whole for Linux with the official toolchain. For the Nashi target tools/build's third step
(`Linux/target.py`, which holds the list `SETS`) compiles only the sets the target's Foundation can
carry, so every file belongs to one set:

| Set | Files | Needs, beyond the standard library, the C library and the value types of Foundation |
|---|---|---|
| core | `Recorder.swift`, `JSONValue.swift`, `Registry.swift`, `Snapshot.swift`, `Parts.swift`, `Lock.swift` | nothing |
| geometry | `JSONGeometry.swift` | `CGFloat`, `CGPoint`, `CGSize`, `CGRect` |
| objects | `JSONObjects.swift` | `NSNull`, `NSNumber`, `NSString`, `NSArray`, `NSDictionary` |
| run-loop | `ProbeRunLoop.swift`, `VirtualClock.swift` | `RunLoop`, `Timer` for `ProbeRunLoop` and the start of a probe; the clock, which a probe uses beside them, goes with them |
| main-queue | no file | `DispatchQueue.main`, `Thread`, `NSLock`: what the self-probe `run_loop` uses |
| uikit | `UIKitSnapshot.swift` | the classes of UIKit |

The core, geometry, run-loop and UIKit sets are built for the target (`TARGET_SETS` of `Linux/target.py`).
Each other set waits for what its row names. The UIKit set supplies structural snapshots on the
target. Text and accessibility observations await the corresponding UIKit APIs, and target colors
are read directly through `getRed` while dynamic colors await trait collections. View samples
use the same bitmap context and `CALayer.render(in:)` on both hosts, reaching the target's
unimplemented API traps while view and layer rendering are incomplete. Screenshots await
`UIGraphicsImageRenderer`.

The core names nothing of another set. A set adds what it has by extending a type of the core
(`Recorder.clock`, `Recorder.snapshot`, `Recorder.samples`) or by a conformance that the core looks for at run time
(`Parts.swift`): the conversion of a recorded value asks the geometry and the object set when
they are there, and `ProbeStart` asks the run-loop set. The oracle host force-loads the static
ProbeKit archive so the objects that supply these conformances are included in the executable.
A build with every set, which the Mac's
and the package's are, records what it did before the sets were told apart; a build without a
set refuses the values of that set like any other value that cannot be made into JSON, and has
no `r.clock`, `ProbeRunLoop`, `r.snapshot`, `r.samples`, or `r.screenshot` to compile against. The UIKit source uses the target host compiler flag `NASHI_TARGET_PROBE_HOST` for the public UIKit APIs still missing on the target.

## API for probes

- `r.record(key, value)`: any value that can be made into JSON: `nil`, `Bool`, the integer types,
  `Double`, `Float`, `CGFloat`, `String`, `Substring`, `Character`, `CGPoint` as `[x, y]`, `CGSize`
  as `[width, height]`, `CGRect` as `[x, y, width, height]`, optionals, `Array`, `ArraySlice`,
  `ContiguousArray`, and dictionaries with `String` keys of these, and `NSNull`, `NSNumber`,
  `NSString`, `NSArray`, and `NSDictionary` with string keys, and a `JSONValue`, which is taken as
  it is. Anything else stops the probe: a set, a range, a struct, a `Date`, `KeyValuePairs`, a
  value that reflects as a dictionary and states a key twice, more than 64 arrays and dictionaries
  inside one another (an empty one counts, and so does a point, size, or rectangle, which is
  written as an array). So do an empty key and a key used twice in one probe.
- `r.record(key, value, as: kind)` chooses the comparison rule of §7.3 for the numbers in the value:

  | `kind` | For | Stops the probe when |
  |---|---|---|
  | `.value` (the default) | everything else | |
  | `.geometry` | a frame, bounds, or position in points | the value holds no number, or one that is NaN or infinite |
  | `.color` | RGBA components, 0...1 for sRGB; an extended-range color may lie outside | the value holds no number, or one that is NaN or infinite |
  | `.sample` | RGBA components of points sampled from content the probe drew | the value holds no number, or one outside 0...1 (divide bytes by 255), NaN and infinite included |

  A tolerance cannot apply to a number that is not finite. Record such a value (the null rectangle,
  for one) with the default kind, where it is written as a string and compared exactly. Members of
  a `.geometry`, `.color`, or `.sample` value that are not numbers are compared exactly.

- `r.record(key, text: TextMeasurement(lines:width:height:))`: a text measurement; each line has
  the UTF-16 `location` and `length` of its character range and its `width` and `height`. A size
  that is negative or not finite, or a negative range member, stops the probe.
- `r.snapshot(key, view, size:)` (UIKit only): gives the view the size, lays it out, records the
  structure. Stops the probe when a side of the size is negative, not finite, or above 10,000
  points, when the root view has a transform (its frame is then undefined; put it in a container),
  and when the host gave the recorder no public class names.
- `r.snapshotCurrent(key, view)` (UIKit only, main actor): lays out an existing hierarchy and
  records its current geometry without assigning a size. Used by the oracle app-tree request.
- `r.samples(key, view, size:, points:)` (UIKit only): gives the view the size, lays it out,
  and renders its layer with `CALayer.render(in:)` into an 8-bit premultiplied RGBA device RGB
  bitmap at one pixel per point. The bitmap dimensions are rounded up. Pass a nonempty array of
  `CGPoint` values relative to the top left of the view. A sample reads the containing pixel and
  records its four stored components divided by 255, in input order, with kind `sample` (2/255
  tolerance per component). A size with either side outside (0, 2048], a transformed root view,
  or a point outside the requested size stops the probe. Use interior points away from edges and
  sample only content drawn by the probe itself.
- `r.screenshot(key, view)` (UIKit only): keeps a PNG for people to look at; never compared. The key
  becomes a file name: letters, digits, `.`, `_`, `-`, not starting with `.`, and unique apart from
  letter case. A view whose bounds are not finite, have no area, or have a side above 2,048 points
  stops the probe.
- `r.clock`: a `VirtualClock`. `schedule(after:)`, `schedule(every:)`, `cancel`, `advance(by:)`,
  `now`, `date`, `pendingCount`. Due actions run in order of due time, then of scheduling. Time is
  kept in whole nanoseconds. The clock drives only what is scheduled on it; timers, queues, and
  dates of the frameworks under test do not follow it. What stops the probe: a time that is NaN,
  infinite, or beyond the clock's range of about 292 years; going back; an interval below one
  nanosecond; an advance that would run more than 100,000 actions, those of advances made from
  inside its actions included; more than 16 advances inside one another (an action may advance the
  clock, which then never goes back); more than 1,000 actions scheduled at one time; a repeating
  action that falls due when its following run would lie beyond the clock's range.
- `ProbeRunLoop.turn(passes)`, `ProbeRunLoop.run(until:timeout:)`, `ProbeRunLoop.run(for:)`: drive
  the current run loop in the default mode. `turn` never waits; the other two let real time pass
  inside the run loop, so record what happened and never how long it took. `passes` is 0...10,000
  and a timeout or duration is 0...1 second (the default timeout is 0.5); anything else, NaN
  included, stops the probe. On the Nashi target the time is the virtual clock's, which the run loop moves where it
  would wait, except in the areas that keep the machine's (`Linux/README.md`, "The clock of a probe"); on the
  simulator and against the toolchain's Foundation it is real time.

## API for hosts

`ProbeFunction` and `RegisteredProbe` are the types of the registration table that
`tools/gen-registry` generates. The docstring of that tool ("The table") is the one statement of
the table's format and of the probe function's type; `RegisteredProbe.tableFormat` is its format
number, and the two change together. A probe function is synchronous, does not throw, and is
written without an isolation or with `@MainActor`; the host calls `run` on the main actor, with a
recorder made for the row's `id`. A table generated in another format, or a row whose ID is not a
probe ID, stops the run.

`ProbeStart.run(passLimit:_:)` is how a host starts each probe on the main thread: from the main
run loop in a build with the run-loop set, so that a probe that drives the run loop also gets what
it put on the main queue (false when the loop has not run the probe after `passLimit` passes), and
by a direct call in a build without it; `ProbeStart.isFromMainRunLoop` says which. `ProbeLock` is
a lock that is not recursive, made of the C library's mutex, for a host built where Foundation has
no lock class; ProbeKit uses it itself.

`Recorder(probeID:publicClassNames:)`, then `resultJSON(sourceSHA256:)` for the document and
`screenshots` for the PNG bodies. The probe ID must be `<Module>/<Area>/<name>` in letters, digits,
and `_`. `publicClassNames` are the class names that have a documentation page; it defaults to the
empty set, with which `snapshot` stops the probe.

`sourceSHA256` is the SHA-256 of the bytes of the probe source, which the contract requires in
every golden and result as `source_sha256`: 64 lowercase hexadecimal digits, anything else stops
the run. `resultJSON()` and `result` give the document without it, which the comparator does not
accept as it stands. All three stop the run when the probe recorded nothing.

ProbeKit writes the document of a probe that ran to its end. The `status` and `trap` members of the
contract describe a probe that did not, and are the host's to write.

## Result document

Pretty-printed with two spaces, keys sorted by UTF-8 bytes, a final newline. The text is produced
by ProbeKit itself, so the same values give the same bytes on both platforms.

```
{
  "probe": "<Module>/<Area>/<name>",
  "records": [ { "key": "...", "kind": "...", "value": ... } ],   in recording order
  "schema": 1,
  "screenshots": [ "<key>", ... ],                                 not compared
  "source_sha256": "<64 hexadecimal digits>"                       with resultJSON(sourceSHA256:)
}
```

`kind` is `value`, `geometry`, `color`, `sample`, `text`, or `snapshot`. The value of a `text`
record is `{ "lines": [ { "range": [location, length], "width", "height" } ], "width", "height" }`.
ProbeKit writes no `scale` on a record, so the comparator takes one pixel as 1/3 pt.

Numbers: an integer is written without a fractional part or an exponent (`2`); a floating-point
number always with one of them (`2.0`, `0.333333`, `1e+300`), rounded to 6 decimal places. The
rounding is of the exact value the number holds, half away from zero, and a result of zero has no
sign. Magnitudes of 2^53 and above have no fractional part and are written as Swift prints them
(`9007199254740992.0`, `1e+300`), in at most 24 characters. JSON has no non-finite numbers; as the
contract says, one is written as the string `"NaN"`, `"+Infinity"`, or `"-Infinity"` and matches
as a string. The document therefore does not tell a NaN from the recorded string `"NaN"`; removing
that needs a change of the contract and a new `schema`.

## Snapshot node

The `snapshot` record's value is the root node below. The comparator applies the snapshot
rules of PROMPT.md §7.3, as described in `tools/comparator/README.md`, to this schema.

| Member | Content |
|---|---|
| `class` | the class name, or `"<private>"` when it is not in `publicClassNames` |
| `frame`, `bounds` | `[x, y, width, height]` |
| `rootFrame` | the view's bounds converted to the window, or to the snapshot's root for a detached hierarchy, for comparing nodes below a `<private>` node |
| `isHidden`, `alpha` | |
| `backgroundColor`, `tintColor` | `[r, g, b, a]` resolved for the view's traits; `null` when the view has no such color; `"<unconvertible>"` when it has one without RGBA components, such as a pattern |
| `text` | `{ "string", "pointSize" }`, only for a public class with text (`UILabel`, `UITextField`, `UITextView`, `UIButton`) |
| `layer` | `position` `[x, y]`, `bounds`, `transform` (m11 ... m44, 16 numbers), `cornerRadius`, `opacity` |
| `accessibility` | `{ "label", "value", "traits", "frame" }`, only when the view is an accessibility element |
| `accessibilityElements` | the same for each element the view lists, only when it lists any |
| `children` | the subviews, in order; kept below a `<private>` node |

## Tests

`Tests/` holds XCTest cases for a `ProbeKitTests` target that imports `ProbeKit` with `@testable`.
The checks behind the public entry points throw, so the tests call them directly, and run
themselves again in a child process to see the public call stop it. The one check that needs a
view, the root transform in `snapshot`, has no test on Linux.

On the simulator, `oracle/OracleHost/Sources/App/SnapshotSelfTest.swift` exercises `r.snapshot`
with a resized root, two nested subviews and a sibling. It checks the complete result document,
including a hidden class name, descendant coordinates, colors, layer values and child order.
OracleHost runs this check before it accepts a probe plan.

The public baseline for simulator verification is `UIKit/Snapshot`. Its nested-view snapshot
must have a golden produced by an oracle run of the item branch. The oracle host obtains the
public class names from `api-docs/<Module>.json`, so the baseline needs the documented `UIView`
class in `api-docs/UIKit.json` to record its public nodes as `UIView`. The snapshot API is available on the Nashi target. The declared view and layer accessors
trap until their implementations are supplied.

`Package.swift` builds this directory as the targets `ProbeKit` and `ProbeKitTests`, so
`tools/build --test` and `make check` compile it and run these tests. `make test` runs
`check-suites`, which asks tools/build for the build and the test run and fails unless the
build log shows every suite named in the `Makefile` passing with at least one test; its docstring
states its exit statuses, and `make check` runs its self-test.

`Tests/RegistryFixture/` holds three probes (`probes/` for the public set, `held/` for the other)
and `RegisteredProbes.swift`, the table `tools/gen-registry` writes for them. All of it is compiled
into `ProbeKitTests`, and the self-test of `tools/gen-registry` fails when that file is not its
output, so the generated table is compiled against ProbeKit in every build.
