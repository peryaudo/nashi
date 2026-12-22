<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGImageInventory

Spec memo for the inventory of the types that `CoreGraphics/CGImage` owns: the declarations that area's
first baseline left out. It began as a baseline item (PROMPT.md §7.6), and it
records declarations only. Values and behavior are in [CGImage.md](CGImage.md).

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), at most one page
per second. `CG` is https://developer.apple.com/documentation/coregraphics.

| Tag | Page |
|---|---|
| [I] | CG/cgimage, the list of members |
| [D] | CG/cgdataprovider, the list of members |
| [bi] | CG/cgbitmapinfo, the list of members |
| [bo] | CG/cgimagebyteorderinfo, the list of members |
| [pf], [ai] | CG/cgimagepixelformatinfo and CG/cgimagealphainfo, the lists of members |
| [ci] | CG/cgimagecomponentinfo and the pages of `integer`, `float` and `init(rawvalue:)` |
| [member] | the page of each member; the `url` of its entry in `api-docs/CoreGraphics.json` |
| [att] | https://developer.apple.com/documentation/testing/attachableasimage |

## Scope

All entries have `"area": "CoreGraphics/CGImage"`, the area that owns the types (ADR-0186). The 53
entries the baseline added name compile probes of its own, under `CoreGraphics/CGImageInventory/`; the
entries that were there keep the probes of `CoreGraphics/CGImage` and `CoreGraphics/BitmapContext`.
The table also counts the entries for `allCases`, `debugDescription`, `==` and `hash(into:)` of
`CGImageComponentInfo`, added with the declarations. So is `CGBitmapInfo.init()`: the empty set, as
`OptionSet` documents it, declared so that the initializers from parts, whose arguments all have
defaults, do not take the call `CGBitmapInfo()`.

| Type | Added | Member pages, all with an entry |
|---|---|---|
| `CGImage` | 14 | 35 |
| `CGDataProvider` | 1 (`typeID`) | 9 |
| `CGBitmapInfo` | 25 | 34 |
| `CGImageByteOrderInfo` | 2 (`order16Host`, `order32Host`) | 9 |
| `CGImageComponentInfo` | 16, the whole type | 3 |

These five type entries have `"membersTranscribed": true`. The last three are here because the area
holds their entries, and an area is not listed on the target while a type in it is incomplete.
[pf] and [ai] list no member without an entry.

No entries: `Copyable`, `Escapable` and `SendableMetatype`, as in the other areas, and the conformance
of `CGImage` to `AttachableAsImage` ("Entries that cannot be probed").

Availability is what each page states; a platform without a version is left out. `CFTypeID`, the type of
`typeID`, has its entry in `api-docs/ImageIO.json`.

## What the declarations say

`CGImage` [I] [member]
- Two failable initializers take a provider of encoded JPEG or PNG data, with `decode`,
  `shouldInterpolate` and `intent` as in the initializer from raw samples. All arguments are required.
- A third takes `headroom`, a `Float`, before the arguments of the initializer from raw samples. iOS 18.0.
- `masking(_:)` takes an image and `copy(maskingColorComponents:)` an array of `CGFloat`; both return an
  optional image.
- High dynamic range: `contentHeadroom`, `shouldToneMap` and
  `containsImageSpecificToneMappingMetadata` are from iOS 18.0; `calculatedContentHeadroom`,
  `contentAverageLightLevel`, `calculatedContentAverageLightLevel`, `copy(contentAverageLightLevel:)` and
  `copyWithCalculatedHDRStats()` from iOS 26.0. The four numbers are `Float` and not optional, the two
  flags `Bool`, the two copies optional images. Every property is read-only.
- `copy` is the base name of four methods, told apart by label: none, `colorSpace`,
  `maskingColorComponents`, `contentAverageLightLevel`.
- `typeID` is a class property, of `CGImage` and of `CGDataProvider` [D].

`CGBitmapInfo` [bi] [member]
- Two initializers build a value from its parts. Every argument has a default: `alpha` `.none`,
  `component` `.integer`, `byteOrder` `.orderDefault`, and in the longer one `pixelFormat` `.packed`.
  The shorter is from iOS 7.0, the longer from iOS 12.0.
- `alpha`, `component`, `byteOrder` and `pixelFormat` read and set the parts.
- The members of `OptionSet` and `SetAlgebra` have pages here: `init(_:)`, `init(arrayLiteral:)`, `isEmpty`
  and fifteen methods. They are deprecated from iOS 27.3, so for the pinned iOS 26.2
  (`oracle/ORACLE_ENV.json`) they are current. `insert(_:)`, `remove(_:)` and `update(with:)` have a
  discardable result.

`CGImageComponentInfo` [ci]: an enumeration over `UInt32` with the cases `integer` and `float`, and a
failable `init(rawValue:)`. `rawValue`, `allCases`, `debugDescription`, `==` and `hash(into:)` have no page under the type; their
entries carry `requirementOf`, and all but `rawValue` name the probes of their conformances.

`CGImageByteOrderInfo.order16Host` and `order32Host` [bo] are static properties, not cases.

## Compile probes

- One probe per added entry, named by its `compileProbe`. It refers to the member with its full types (a
  closure of a stated function type, or a key path) and calls nothing that needs an image.
- A settable property needs a writable key path; a mutating method an `inout` parameter.
- The entries from iOS 18.0 and 26.0 may need an availability condition.
- The probe of each `CGBitmapInfo` initializer also refers to a call with no argument but its last one
  (`byteOrder`, or `pixelFormat`), which compiles only if the arguments before it have defaults.
- `typeID` needs `CoreFoundation` imported for `CFTypeID`.

## Unspecified: confirm with a probe

Whether the pinned Xcode 26.3 SDK declares what the pages show. Each point has two answers: the probe
compiles, or the compiler rejects it.

- U1. `CGImageComponentInfo` and its members. Its page states iOS 2.0, but it belongs to a set of names
  that stands in for constants deprecated only from iOS 27.3.
- U2. `CGBitmapInfo.alpha`, `component`, `byteOrder`, `pixelFormat` and the two initializers from parts,
  for the same reason. `alpha`, `byteOrder` and `pixelFormat` do not name `CGImageComponentInfo`, so they can be
  declared when it is not: one probe each. The two initializers and `component` depend on U1.
- U3. `CGImageByteOrderInfo.order16Host` and `order32Host`, for the same reason.
- U4. Whether `CGImageComponentInfo` has each of the seven listed conformances: one probe each. The
  oracle compiler rejected three that the page of `CGInterpolationQuality` lists
  ([ImageDrawing.md](ImageDrawing.md), "Scope").

An entry the oracle compiler rejects because the SDK has no such declaration does not stay in `api-docs`
as a current one (PROMPT.md §7.5 step 2): it is removed and listed in
`docs/known-gaps/CoreGraphics/CGImage.md` with the run that showed it. If a whole type is missing, so are
the entries that name it.

## Entries that cannot be probed

[I] lists a conformance of `CGImage` to `AttachableAsImage`. [att] says the protocol comes with Swift
6.3 and Xcode 26.4, later than the pinned Xcode 26.3, so no golden can be recorded. It has no entry and
is in the area's gaps file.

## Not probed

No behavior is probed here.

| Members | Behavior |
|---|---|
| `masking(_:)`, `copy(maskingColorComponents:)` | `CoreGraphics/ClipMasks` |
| the JPEG and PNG initializers; high dynamic range | none |
| the parts of `CGBitmapInfo` and how they change the raw value; its set operations; the raw values, `allCases` and `debugDescription` of `CGImageComponentInfo` | none |

No rule generates the raw values and texts of the cases of `CGImageComponentInfo`: whoever probes them
records both cases whole.

On the target two answers come from elsewhere, though no probe of this area records them:

- `order16Host` and `order32Host` are `order16Little` and `order32Little`: the pages [bo] describe the
  host's byte order, both of Nashi's architectures are little-endian, and the golden
  `CoreGraphics/CGImage/bitmap_constants` records the values 4096 and 8192 for the two host constants.
- `typeID` of `CGImage` and `CGDataProvider` is the number `CFGetTypeID` answers for an instance
  ([Basics.md](../CoreFoundation/Basics.md)). The number is Nashi's own; only equality means anything.

Every other member in the table ends the process with `nashiUnimplemented`.
