<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ColorSpaces

Spec memo for `CGColorSpace` beyond what [CGColor.md](CGColor.md) records (PROMPT.md §7.6 step 2, a
baseline area: nothing under `Sources/`). Documentation statements are own-words summaries of the
cited pages. The oracle has not run for this area; every point under "Unspecified" is open.

## Sources

Fetched 2026-12-19 from developer.apple.com, at most one page per second, as the DocC data under
`https://developer.apple.com/tutorials/data/documentation/<path>.json`. `S` stands for
`https://developer.apple.com/documentation/coregraphics/cgcolorspace`, `F` for
`https://developer.apple.com/documentation/coregraphics`.

| Tag | Page |
|---|---|
| [S] | S |
| [names] | S/<constant in lower case>, one page for each constant of the table below |
| [init] | S/init(name:) |
| [icc] | S/init(iccdata:) |
| [iccP] | S/init(iccprofiledata:) (deprecated, refers to [icc]) |
| [copyI] | S/copyiccdata() |
| [iccG] | S/iccdata (deprecated, refers to [copyI]) |
| [idx] | S/init(indexedbasespace:last:colortable:) |
| [base] | S/basecolorspace |
| [table] | S/colortable |
| [get] | S/name, S/model, S/numberofcomponents |
| [out] | S/supportsoutput |
| [wide] | S/iswidegamutrgb |
| [hdr] | S/ishdr() (a declaration only) |
| [cmyk] | F/cgcolorspacecreatedevicecmyk() |
| [test] | F/cgcolorspaceusesextendedrange(_:), F/cgcolorspaceusesitur_2100tf(_:), F/cgcolorspaceispqbased(_:), F/cgcolorspaceishlgbased(_:) (declarations only) |
| [var] | F/cgcolorspacecreatelinearized(_:), F/cgcolorspacecreateextended(_:), F/cgcolorspacecreateextendedlinearized(_:), F/cgcolorspacecreatecopywithstandardrange(_:), F/cgcolorspacecopybasecolorspace(_:) (declarations only) |
| [gen] | F/kcgcolorspacegenericrgb, F/kcgcolorspacegenericgray, F/cgcolorspacegetname (Objective-C pages) |
| [CF] | https://developer.apple.com/documentation/corefoundation/cfdata, /cftyperef, /cfpropertylist |
| [OV] | https://github.com/swiftlang/swift/blob/swift-5.3-RELEASE/stdlib/public/Darwin/CoreGraphics/CoreGraphics.swift and `Private.swift` beside it (Apple's official OSS, an old release) |

## Scope

The 53 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/ColorSpaces"`:

- the 33 name constants of [S] that `CoreGraphics/CGColor` does not have;
- `init(iccData:)`, `init(iccProfileData:)`, `copyICCData()`, `iccData`;
- `init(indexedBaseSpace:last:colorTable:)`, `baseColorSpace`, `colorTable`;
- `supportsOutput`, `isWideGamutRGB`, `isHDR()`;
- the functions of [test] and [var], and `CGColorSpaceCreateDeviceCMYK()`.

`init(name:)`, `name`, `model`, `numberOfComponents`, `==`, the hash members, the four constants
`sRGB`, `extendedSRGB`, `genericGrayGamma2_2` and `extendedGray`, and the device RGB and gray spaces
keep their entries in `CoreGraphics/CGColor`. Probes of this area use them on the new spaces, and
use those spaces as inputs of the new members.

Outside the area, listed in `docs/known-gaps/CoreGraphics/ColorSpaces.md`: calibrated, Lab, pattern,
property-list, platform-reference and data-provider initializers, `copyPropertyList()`, `typeID`, and the
`Codable` and CoreVideo conformances. Conversion of colors between the new spaces is not part of the
item's goal either; the few conversions asked for below only identify a space or a table entry.

How the entries were transcribed:

- Availability and deprecation are what each page states; a platform without a version is left out.
- The pages write the constants as `class let`; the entries keep that form, as in CGColor.md.
- Six entries are deprecated on iOS: `displayP3_PQ_EOTF` and `itur_2020_PQ_EOTF` (13.4),
  `itur_2020_PQ` and `itur_2020_HLG` (14.0), `iccData` and `init(iccProfileData:)` (11.0).
- The newest entries on iOS are `coreMedia709` and `CGColorSpaceCopyBaseColorSpace(_:)`, 18.0. The pinned
  oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`), so it has every entry.
- `CFData` and `CFTypeRef` in the signatures belong to CoreFoundation and get no entry here.
  `CFData` is bridged with `NSData`, and `CFTypeRef` is an alias of `AnyObject` [CF], so a probe writes
  `data as CFData` and `space.copyICCData() as Data?`.
- [gen] are Objective-C pages without a Swift declaration, so they have no entry. [OV] notes that
  the generic RGB name is unavailable in Swift. Their spaces are reached with the literal names
  `kCGColorSpaceGenericRGB` and `kCGColorSpaceGenericGray`, which the goldens
  `space_generic_rgb_name_lookup` and `space_generic_gray_name_lookup` of `CoreGraphics/CGColor` accept.

Each entry names its own probe in `compileProbe`.

## Documented behavior

Names
- D1. `init(name:)` takes a name from the list of system-defined spaces and gives `nil` on failure [init].
  `name` is the name the space was created with [get].
- D2. What the pages say of each space [names]. "-" marks a page that has only a declaration.

| Constant | Primaries or kind | Transfer function | Range and remarks |
|---|---|---|---|
| `displayP3` | DCI P3, white D65 | sRGB | |
| `displayP3_HLG` | DCI P3, white D65 | HLG | |
| `displayP3_PQ_EOTF` | DCI P3, white D65 | PQ | deprecated |
| `displayP3_PQ` | - | - | |
| `extendedDisplayP3` | - | - | |
| `linearDisplayP3` | - | - | |
| `extendedLinearDisplayP3` | DCI P3, white D65 | linear | below 0 and above 1 |
| `linearSRGB` | as `sRGB` | linear | |
| `extendedLinearSRGB` | as `linearSRGB` | linear | below 0 and above 1 |
| `linearGray` | gray | linear | |
| `extendedLinearGray` | as `linearGray` | linear | below 0 and above 1 |
| `genericCMYK` | CMYK | not stated | |
| `genericRGBLinear` | as generic RGB | linear | |
| `genericXYZ` | CIE 1931 XYZ | not stated | |
| `genericLab` | Lab | not stated | |
| `acescgLinear` | ACEScg | not stated | |
| `adobeRGB1998` | Adobe RGB (1998) | not stated | |
| `dcip3` | DCI P3, digital cinema | not stated | |
| `rommrgb` | ROMM RGB | not stated | |
| `itur_709` | BT.709 | not stated | |
| `itur_709_HLG`, `itur_709_PQ` | - | - | |
| `coreMedia709` | - | - | |
| `itur_2020` | BT.2020 | not stated | |
| `itur_2020_sRGBGamma` | - | - | |
| `itur_2020_HLG` | as `itur_2020` | HLG | values 0 to 12; deprecated |
| `itur_2020_PQ_EOTF` | as `itur_2020` | PQ | 1.0 stands for 100 nits; deprecated |
| `itur_2020_PQ` | - | - | deprecated |
| `linearITUR_2020`, `extendedITUR_2020` | - | - | |
| `extendedLinearITUR_2020` | as `itur_2020` | linear | below 0 and above 1 |
| `itur_2100_HLG`, `itur_2100_PQ` | - | - | |

Properties
- D3. `isWideGamutRGB` tells whether an RGB space covers a significant part of the NTSC gamut [wide].
  The page gives no threshold and says nothing of spaces that are not RGB.
- D4. `supportsOutput` tells whether the space can serve as a destination space [out].
- D5. [hdr], [test] and [var] say nothing beyond names and types. Of [var], the linearized, extended and
  extended linearized variants are optional; the copy with standard range and the base space of
  `CGColorSpaceCopyBaseColorSpace(_:)` are not.
- D6. The device CMYK space is device dependent, and its colors are not transformed for output [cmyk].

ICC data
- D7. `copyICCData()` gives the profile, or `nil` when the space has none [copyI]. `iccData` is the older
  form [iccG].
- D8. `init(iccData:)` makes a space from a profile held in the given object [icc]; the parameter is a
  `CFTypeRef`, where the older initializer takes `CFData` [iccP]. Both are failable.

Indexed spaces
- D9. An indexed space has a base space and a table of colors of it. The table holds
  m * (last + 1) bytes, m being the number of components of the base, color after color with the
  components of one color together. A byte 0 to 255 is scaled to the range of its component [idx].
- D10. `last` is the greatest valid index and is at most 255 [idx]. The page also speaks of up to 255
  entries, where last = 255 makes 256 (X2).
- D11. `baseColorSpace` is the base of an indexed or a pattern space [base]. The page does not say what other
  spaces give.
- D12. `colorTable` is the table in the format of creation for an indexed space, and `nil` for every other
  one [table]. In [OV] it asks whether `model` is `.indexed` and has as many bytes as the
  table count times the components of the base (1 when there is no base).

## Known from goldens of CoreGraphics/CGColor

Not to be probed again for their own sake. Names of goldens in
`conformance/goldens/CoreGraphics/CGColor/`.

- Names, models and component counts of the two device spaces, sRGB, extended sRGB, gamma 2.2 gray
  and extended gray (`space_device_rgb`, `space_device_gray`, `space_srgb`, `space_extended_srgb`,
  `space_gamma_gray`, `space_extended_gray`). The device spaces have names too.
- Two lookups of one name give one object, for the extended linear pair, the generic pair and the
  device pair (the `space_identity_*` goldens).
- The raw values of `CGColorSpaceModel` (`CGColorSpaceModel_raw_domain`), by which models are recorded.

## How to record

- "All spaces" below means 42 inputs: the 37 name constants of [S] (the 33 of this area and the four
  of CGColor), the literals for generic RGB and generic gray, and device RGB, gray and CMYK.
- No rule generates the answers of N1 to N8, V1 and V2: each is one datum per space, so the domain must
  be recorded whole, all spaces, every one under its constant's name as the key. A later
  implementation needs each entry.
- Record a returned space by `name` (or nil), the raw `model`, `numberOfComponents`, the two
  properties and the five tests, and by equality with the named space it is expected to be.
- Never record the bytes of a profile, whole or in part beyond the header fields that I2 names, and no
  table made from them: a profile is Apple's data (§2.1.8). Bytes are compared inside the probe and
  the verdict is recorded.
- The two functions with a non-optional result may have nothing to return for some space. Reading
  such a result is not safe in Swift, so every input of V2 that is not an RGB or gray named space
  gets a probe file of its own.
- Every input that may end the process gets a probe of its own (I5, X2).
- A table passed to the indexed initializer always has at least 4 * 257 bytes, so that no `last` the probes
  use reads past its end.

## Unspecified: confirm with a probe

Declarations
- C1. Whether all 53 entries compile with the types of `api-docs`, the six deprecated ones
  included: a warning, or an error that makes them unavailable.

Named spaces, each over all spaces
- N1. The string behind each constant. Candidates: `kCGColorSpace` followed by the constant's name with
  some capitalization, or another text. Whether a deprecated constant has the text of its successor
  (`itur_2020_PQ_EOTF`, `itur_2020_PQ` and `itur_2100_PQ`; `itur_2020_HLG` and `itur_2100_HLG`;
  `displayP3_PQ_EOTF` and `displayP3_PQ`).
- N2. Whether `init(name:)` gives a space for each constant, the deprecated ones included.
- N3. Whether `name` of that space is the string given, or that of another constant.
- N4. `model`, for `genericXYZ` in particular: XYZ, RGB or unknown; for `genericLab`: Lab or unknown.
- N5. `numberOfComponents`.
- N6. `isWideGamutRGB`. Candidates for the threshold show in `adobeRGB1998`, `genericRGBLinear`, `itur_709`
  and the P3 family; whether the extended, linear, HLG and PQ variants follow their base; what
  gray, CMYK, Lab and XYZ spaces give.
- N7. `supportsOutput`. Candidates: true for all, false for Lab and XYZ, false for extended or HDR spaces.
- N8. `isHDR()`, `CGColorSpaceUsesExtendedRange(_:)`, `CGColorSpaceUsesITUR_2100TF(_:)`,
  `CGColorSpaceIsPQBased(_:)` and `CGColorSpaceIsHLGBased(_:)`. The record tells whether the third is
  the union of the last two, and whether `isHDR()` is that union or counts extended linear
  spaces too.
- N9. Two lookups of one name: the same object for each constant, or distinct but equal ones.

Variants
- V1. For all spaces, the results of `CGColorSpaceCreateLinearized(_:)`, `CGColorSpaceCreateExtended(_:)` and
  `CGColorSpaceCreateExtendedLinearized(_:)`: nil, or a space, with the record described above. Where the
  documentation has a constant for the variant (`linearSRGB`, `extendedSRGB`, `extendedLinearSRGB`, and
  so for Display P3, BT.2020 and gray): whether the result equals that named space, is the same
  object, and has its name. Where it has none (Adobe RGB, ROMM RGB, DCI P3, BT.709, the HLG and PQ
  spaces, generic RGB): nil, or a space without a name.
- V2. The same for `CGColorSpaceCreateCopyWithStandardRange(_:)` and `CGColorSpaceCopyBaseColorSpace(_:)`.
  Candidates: the standard-range copy of an extended space is the named space without
  "extended", of an HLG or PQ space the space itself or an SDR one, and of any other space the same
  object; the base is the encoded standard-range space of the same primaries, the input itself, or
  for an indexed space its base.
- V3. A variant of a space that is already that variant (linearized `linearSRGB`, extended `extendedSRGB`,
  extended linearized `extendedLinearSRGB`, standard range of `sRGB`): the same object, an equal one, or nil.
  Extended of `linearSRGB` and linearized of `extendedSRGB`: `extendedLinearSRGB`, or another.
- V4. The variants of a space made from ICC data (sRGB, Display P3) and of an indexed space over sRGB.

ICC data
- I1. For all spaces, whether `copyICCData()` is nil. Candidates for nil: the device spaces, the extended
  ones, XYZ, Lab.
- I2. Where it is not nil: whether the big-endian number in bytes 0 to 3 is the length of the data, the
  signature text at bytes 36 to 39, the color space signature at bytes 16 to 19, the connection
  space at 20 to 23, and the major version in byte 8. These are the header fields of the ICC profile
  format, a public standard; the first two tell whether the probe reads it rightly. The length is
  recorded in separate probes, since a profile that Nashi supplies itself need not have it.
- I3. Two calls on one space: equal bytes. Whether `iccData` gives the same bytes as `copyICCData()`.
- I4. Reading back: for every named space with data, what `init(iccData:)` gives from it: nil or a
  space; its `name` (nil, or the original one); the rest of the record; equality and identity with
  the original; whether its own `copyICCData()` has the same bytes. An extended or
  HDR space tells whether its range survives the profile. A color (0.2, 0.4, 0.6) of the new space
  and one of the original, both converted to sRGB: equal within the tolerance, or not.
- I5. What `init(iccData:)` accepts: `CFData`, an `NSData`, an `NSMutableData`; empty data; the first 64, the
  first 128 and all but the last byte of a good profile; a good profile followed by 16 more
  bytes; 256 bytes of zero; an `NSString`; an `NSNumber`. nil, a space, or the end of the process.
- I6. `init(iccProfileData:)` with the good, the empty and the truncated data: the same results as I5 or not.
- I7. Two spaces made from the same bytes: equal, identical, of equal hash. Two made from the profiles
  of different spaces: unequal.
- I8. A mutable data object changed after the space was made: whether the space's profile stays.

Indexed spaces
- X1. Bases sRGB, device RGB, gamma 2.2 gray, device gray, generic CMYK, device CMYK, Lab and XYZ, with last
  = 2 and unequal bytes: nil or a space; its `name`; `model` (indexed, or other);
  `numberOfComponents` (1, or that of the base); `baseColorSpace` equal and identical to the one
  given; `colorTable` with its length and bytes.
- X2. `last` of 0, 1, 254, 255, 256 and -1: nil or a space, and the length of the table.
- X3. Bases that may be refused or replaced: `extendedSRGB`, `extendedLinearSRGB`, `itur_2100_PQ`,
  `displayP3`, a space from ICC data, and another indexed space.
- X4. `baseColorSpace` and `colorTable` of spaces that are not indexed (sRGB, gray, CMYK, Lab, extended
  sRGB, device RGB): nil, or for the base another space. Record base presence separately from its name.
- X5. The table array changed after creation: whether `colorTable` keeps the old bytes.
- X6. `isWideGamutRGB`, `supportsOutput`, `isHDR()`, the four functions of [test] and `copyICCData()` of an
  indexed space over sRGB and over Display P3: those of the base, or false and nil.
- X7. Equality, identity and hash: same base and table; tables that differ in the last byte; tables
  with a common start and different `last`; the same table over sRGB and over device RGB; an indexed
  space and its base.
- X8. A color of an indexed space over sRGB with last = 2 and index 0, 1, 2, 3, -1, 0.4, 0.5 and 1.5: nil or
  its components (clamped, rounded or kept), and its conversion to sRGB: nil, or the table's color
  as byte / 255, which also shows how a fractional index is taken. The same for index 1 over
  Lab, for the scaling of a byte to the range of a component other than 0 to 1.
  Test three lightness levels at neutral chroma and two small independent chroma
  steps. Compare indexed conversion to a direct Lab color made with candidate
  components L = byte * 100 / 255, a and b = byte - 128, in both sRGB and
  extended sRGB. These are hypotheses to distinguish in the oracle, not established
  scaling rules.

Equality
- E1. Every pair among all spaces: which are equal. Recorded as the list of equal pairs with
  different keys, and the count of distinct spaces in a `Set`. Candidates: none but the deprecated names
  with their successors; or also spaces of the same primaries and curve under different names
  (`itur_709` and `coreMedia709`).
- E2. Whether equal spaces have equal `hashValue`, over the pairs E1 finds and the same-name lookups.

## Not probed

- Conversion and drawing in the new spaces: their matrices, transfer functions and white points. The inputs
  that would settle them are ramps and primaries of each space converted to `extendedLinearSRGB`. The
  open `Float` arithmetic of CGColor.md, "Not probed", is not taken up here.
- Whether the profile of a space describes the same colors as the space, beyond the one color of I4.
- A table shorter than m * (last + 1) bytes: creation would read past the caller's memory [idx], so a
  result means nothing.
- Pattern spaces as an input of the members of this area: they need the pattern initializer, which is
  outside the area.

## Probe coverage

The public probes record the full name domain in groups, with separate records for
names, models, component counts, output support, gamut and HDR/transfer tests.
Variant probes record returned spaces and compare them with the input and the
space looked up by the returned name. ICC probes record header fields, lengths,
byte equality, recreated spaces, representative conversions and malformed inputs.
Indexed probes record the base, table, boundary indices, equality, mutation and
conversion. The equality matrix covers every pair of the named and device spaces.

## Holdout coverage

Additional observations sample named-space properties, transfer tests, the five
variant functions, ICC recreation and repeated profile reads, and indexed spaces
with different tables, bases, indices, and equality inputs. They also sample the
effect of changing mutable ICC data after creation. The oracle has yet to run.

## Ended the process

The first oracle request reported process termination for the public base-copy
probes on named and device spaces. These call
`CGColorSpaceCopyBaseColorSpace(_:)` on a newly created, non-indexed
`CGColorSpace`, then inspect the result. The report does not locate the
terminating statement. Other public comparisons returned a nil name and no
equality or identity match for the base-copy result on RGB and gray families,
including an sRGB space recreated from ICC data, for which the presence test
was false. Although the function is declared non-optional, the result can
behave as nil. The repaired probes test presence explicitly before accessing
members of the result. The existing non-indexed base property probes and
named comparison probes observe the nearby behavior. The indexed-base
variant probes exercise the nearest alternate receiver state. The precise
precondition for termination remains to be confirmed by the next oracle run.
