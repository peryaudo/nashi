<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/CGPathInventory

Spec memo for the inventory of `CGPath` and `CGMutablePath`: it checks the entries of
`api-docs/CoreGraphics.json` against the members the documentation lists and adds what was missing. It is
a baseline item (PROMPT.md §7.6) with nothing under `Sources/`, and it records declarations only.
Behavior is in [CGPath.md](CGPath.md) and [PathDerived.md](PathDerived.md).

## Sources

Fetched 2026-12-19 from developer.apple.com (the JSON form of each reference page), at most one page
per second. `CG` is https://developer.apple.com/documentation/coregraphics.

| Tag | Page |
|---|---|
| [P] | CG/cgpath, the list of members |
| [M] | CG/cgmutablepath, the list of members |
| [el], [ty] | CG/cgpathelement and CG/cgpathelementtype, the lists of members |
| [id] | CG/cgpath/typeid |

## Scope

All entries have `"area": "CoreGraphics/CGPath"`, the area that owns the types (ADR-0186).

| Type | Member pages listed | Had an entry | Added |
|---|---|---|---|
| `CGPath` [P] | 28 | 27 | 1 (`typeID`) |
| `CGMutablePath` [M] | 15 | 15 | 0 |
| `CGPathElement` [el] | 3 | 3 | 0 |
| `CGPathElementType` [ty] | 6 | 6 | 0 |

- [P] also lists `CGPathApplierFunction`, `CGPathElement` and `CGPathElementType`, which are types of the
  module with entries of their own, not members.
- [M] also lists `mutableCopy()` and `mutableCopy(using:)`. Their pages are those of `CGPath`, so they
  have one entry each, under `CGPath`.
- [P] and [M] list the conformances `Equatable` and `Hashable`; both types have an entry for each.
- `CGPath` and `CGMutablePath` have `"membersTranscribed": true`.
- The 68 entries the area had each name a compile probe with a golden, in `CoreGraphics/BitmapContext`
  (13), `CoreGraphics/CGPath` (42) or `CoreGraphics/PathDerived` (13). They keep them, as in
  [CGImageInventory.md](CGImageInventory.md); only the added entry needs a probe of this item.
- No entry: `SendableMetatype`, as in the other areas, and the C functions
  (`docs/known-gaps/CoreGraphics/CGPath.md`).

## What the declaration says

`CGPath.typeID` [id] is a read-only class property of type `CFTypeID`, the number by which Core
Foundation identifies the type. Available from iOS 2.0; the page gives no version for tvOS, so the entry
leaves tvOS out. `CFTypeID` has its entry in `api-docs/ImageIO.json`.

## Compile probes

One: `CoreGraphics/CGPathInventory/compile_CGPath_typeID`. It assigns `CGPath.typeID` to a constant
annotated `CFTypeID` and imports `CoreFoundation` for that name. It does not record the number.

## Unspecified: confirm with a probe

- U1. Whether the pinned SDK declares `typeID` on `CGPath` as [id] shows it: the probe compiles, or the
  compiler rejects it. If it is rejected because there is no such declaration, the entry is removed and
  listed in `docs/known-gaps/CoreGraphics/CGPath.md` with the run that showed it (PROMPT.md §7.5 step 2).

## Not probed

- The value of `typeID`: whether it is the same in two launches, equals `CFGetTypeID` of a `CGPath` and of
  a `CGMutablePath`, equals `CGMutablePath.typeID`, and differs from `CGColor.typeID`. Comparing these
  within one probe would settle all but the first; that needs two launches.
- All other behavior: `CoreGraphics/CGPath` and `CoreGraphics/PathDerived`.
