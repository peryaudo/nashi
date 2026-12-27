<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ColorSpaces

Spec memo for `CGColorSpace` beyond what [CGColor.md](CGColor.md) records (PROMPT.md §7.6 step 2),
implemented in `Sources/CoreGraphics/CGColorSpace.swift`. Documentation statements are own-words summaries of the
cited pages. The oracle goldens record the observations under "Oracle answers".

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

The 54 entries of `api-docs/CoreGraphics.json` with `"area": "CoreGraphics/ColorSpaces"`:

- the 33 name constants of [S] that `CoreGraphics/CGColor` does not have;
- `init(iccData:)`, `init(iccProfileData:)`, `copyICCData()`, `iccData`;
- `init(indexedBaseSpace:last:colorTable:)`, `baseColorSpace`, `colorTable`;
- `supportsOutput`, `isWideGamutRGB`, `isHDR()`;
- the functions of [test] and [var], and `CGColorSpaceCreateDeviceCMYK()`;
- `CFTypeRef`, which the signature of `init(iccData:)` names.

`init(name:)`, `name`, `model`, `numberOfComponents`, `==`, the hash members, the four constants
`sRGB`, `extendedSRGB`, `genericGrayGamma2_2` and `extendedGray`, and the device RGB and gray spaces
keep their entries in `CoreGraphics/CGColor`. Probes of this area use them on the new spaces, and
use those spaces as inputs of the new members.

`init(patternBaseSpace:)` belongs to `CoreGraphics/Patterns` ([Patterns.md](Patterns.md)).

Outside the area, listed in `docs/known-gaps/CoreGraphics/ColorSpaces.md`: calibrated, Lab,
property-list, platform-reference and data-provider initializers, `copyPropertyList()`, `typeID`, and the
`Codable` and CoreVideo conformances. Conversion of colors between the new spaces was not part of the
item's goal either; the few conversions asked for below only identify a space or a table entry. The
item `CoreGraphics/WideSpaceConversions` adds some of them ("Wide spaces").

How the entries were transcribed:

- Availability and deprecation are what each page states; a platform without a version is left out.
- The pages write the constants as `class let`; the entries keep that form, as in CGColor.md.
- Six entries are deprecated on iOS: `displayP3_PQ_EOTF` and `itur_2020_PQ_EOTF` (13.4),
  `itur_2020_PQ` and `itur_2020_HLG` (14.0), `iccData` and `init(iccProfileData:)` (11.0).
- The newest entries on iOS are `coreMedia709` and `CGColorSpaceCopyBaseColorSpace(_:)`, 18.0. The pinned
  oracle is iOS 26.2 (`oracle/ORACLE_ENV.json`), so it has every entry.
- `CFData` and `CFTypeRef` in the signatures belong to CoreFoundation. `CFData` has its entry in
  `CoreGraphics/CGImage`. `CFData` is bridged with `NSData`, and `CFTypeRef` is an alias of `AnyObject` [CF], so a probe writes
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
- The answers of N1 to N8, V1 and V2 are one datum per space, so the domain must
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

## Oracle answers

Each citation below names a public golden in `conformance/goldens/CoreGraphics/ColorSpaces/`
(with the `.json` suffix omitted). Number ranges refer to every golden in the range.

Declarations
- C1. All 53 compile probes record `compiled=true`, including the six deprecated entries
  (`compile_*`). The goldens do not record compiler warnings.

Named spaces
- N1–N8. The following table records the whole 42-input domain.
  `constant_text_1`–`6` record the literal texts of all 37 constants, matching their returned
  names below. `named_creation_1`–`6` record successful creation for every input.
  `name_1`–`6`, `model_1`–`6`, `component_count_1`–`6`,
  `wide_gamut_1`–`6` and `extended_range_test_1`–`6` give the remaining columns.
  Every input supports output (`output_support_1`–`6`). Both `isHDR()` and
  `CGColorSpaceUsesITUR_2100TF` are true exactly for the rows marked PQ or HLG.
  The two individual transfer tests match their respective marks
  (`hdr_test_1`–`6`, `itur_transfer_test_1`–`6`, `pq_test_1`–`6`, `hlg_test_1`–`6`).

| Input | Name | Raw model | Components | Wide | Extended | Transfer |
|---|---|---:|---:|---|---|---|
| `displayP3` | `kCGColorSpaceDisplayP3` | 1 | 3 | yes | no | — |
| `displayP3_HLG` | `kCGColorSpaceDisplayP3_HLG` | 1 | 3 | yes | no | HLG |
| `displayP3_PQ_EOTF` | `kCGColorSpaceDisplayP3_PQ` | 1 | 3 | yes | no | PQ |
| `extendedLinearDisplayP3` | `kCGColorSpaceExtendedLinearDisplayP3` | 1 | 3 | yes | yes | — |
| `linearSRGB` | `kCGColorSpaceLinearSRGB` | 1 | 3 | no | no | — |
| `extendedLinearSRGB` | `kCGColorSpaceExtendedLinearSRGB` | 1 | 3 | yes | yes | — |
| `linearGray` | `kCGColorSpaceLinearGray` | 0 | 1 | no | no | — |
| `extendedLinearGray` | `kCGColorSpaceExtendedLinearGray` | 0 | 1 | no | yes | — |
| `genericCMYK` | `kCGColorSpaceGenericCMYK` | 2 | 4 | no | no | — |
| `genericRGBLinear` | `kCGColorSpaceGenericRGBLinear` | 1 | 3 | no | no | — |
| `genericXYZ` | `kCGColorSpaceGenericXYZ` | 7 | 3 | no | yes | — |
| `genericLab` | `kCGColorSpaceGenericLab` | 3 | 3 | no | no | — |
| `acescgLinear` | `kCGColorSpaceACESCGLinear` | 1 | 3 | yes | no | — |
| `adobeRGB1998` | `kCGColorSpaceAdobeRGB1998` | 1 | 3 | yes | no | — |
| `dcip3` | `kCGColorSpaceDCIP3` | 1 | 3 | yes | no | — |
| `itur_709` | `kCGColorSpaceITUR_709` | 1 | 3 | no | no | — |
| `rommrgb` | `kCGColorSpaceROMMRGB` | 1 | 3 | yes | no | — |
| `itur_2020` | `kCGColorSpaceITUR_2020` | 1 | 3 | yes | no | — |
| `itur_2020_HLG` | `kCGColorSpaceITUR_2100_HLG` | 1 | 3 | yes | no | HLG |
| `itur_2020_PQ_EOTF` | `kCGColorSpaceITUR_2100_PQ` | 1 | 3 | yes | no | PQ |
| `extendedLinearITUR_2020` | `kCGColorSpaceExtendedLinearITUR_2020` | 1 | 3 | yes | yes | — |
| `coreMedia709` | `kCGColorSpaceCoreMedia709` | 1 | 3 | no | no | — |
| `displayP3_PQ` | `kCGColorSpaceDisplayP3_PQ` | 1 | 3 | yes | no | PQ |
| `extendedDisplayP3` | `kCGColorSpaceExtendedDisplayP3` | 1 | 3 | yes | yes | — |
| `extendedITUR_2020` | `kCGColorSpaceExtendedITUR_2020` | 1 | 3 | yes | yes | — |
| `itur_2020_PQ` | `kCGColorSpaceITUR_2100_PQ` | 1 | 3 | yes | no | PQ |
| `itur_2020_sRGBGamma` | `kCGColorSpaceITUR_2020_sRGBGamma` | 1 | 3 | yes | no | — |
| `itur_2100_HLG` | `kCGColorSpaceITUR_2100_HLG` | 1 | 3 | yes | no | HLG |
| `itur_2100_PQ` | `kCGColorSpaceITUR_2100_PQ` | 1 | 3 | yes | no | PQ |
| `itur_709_HLG` | `kCGColorSpaceITUR_709_HLG` | 1 | 3 | no | no | HLG |
| `itur_709_PQ` | `kCGColorSpaceITUR_709_PQ` | 1 | 3 | no | no | PQ |
| `linearDisplayP3` | `kCGColorSpaceLinearDisplayP3` | 1 | 3 | yes | no | — |
| `linearITUR_2020` | `kCGColorSpaceLinearITUR_2020` | 1 | 3 | yes | no | — |
| `sRGB` | `kCGColorSpaceSRGB` | 1 | 3 | no | no | — |
| `extendedSRGB` | `kCGColorSpaceExtendedSRGB` | 1 | 3 | yes | yes | — |
| `genericGrayGamma2_2` | `kCGColorSpaceGenericGrayGamma2_2` | 0 | 1 | no | no | — |
| `extendedGray` | `kCGColorSpaceExtendedGray` | 0 | 1 | no | yes | — |
| `genericRGB` | `kCGColorSpaceGenericRGB` | 1 | 3 | no | no | — |
| `genericGray` | `kCGColorSpaceGenericGray` | 0 | 1 | no | no | — |
| `deviceRGB` | `kCGColorSpaceDeviceRGB` | 1 | 3 | no | no | — |
| `deviceGray` | `kCGColorSpaceDeviceGray` | 0 | 1 | no | no | — |
| `deviceCMYK` | `kCGColorSpaceDeviceCMYK` | 2 | 4 | no | no | — |

- N9. All repeated lookups record identical objects, equality and equal hashes
  (`repeated_lookup_1`–`6`).

Variants
- V1. The complete per-input records, including returned traits, equality and identity,
  are `linearized_variant_1`–`6`, `extended_variant_1`–`6` and
  `extended_linearized_variant_1`–`6`. All three return nil for generic CMYK,
  XYZ, Lab and the three device spaces. Extended alone also returns nil for every PQ and HLG
  input. The other results are named variants or unnamed spaces. Each named result is
  identical to the lookup by its returned name. Linearized and extended-linearized
  map the BT.709 named family (except coreMedia709) to linear sRGB and extended linear
  sRGB respectively. The unnamed results are distinct and unequal to their inputs,
  including linearization of genericRGBLinear and acescgLinear.

The result names for V1 and V2 follow. Named results omit the `kCGColorSpace`
prefix, `nil` means absent, and `unnamed` means a present space with a nil name.

| Input | Linearized | Extended | Extended linearized | Standard range |
|---|---|---|---|---|
| `displayP3` | LinearDisplayP3 | ExtendedDisplayP3 | ExtendedLinearDisplayP3 | DisplayP3 |
| `displayP3_HLG` | LinearDisplayP3 | nil | ExtendedLinearDisplayP3 | DisplayP3_HLG |
| `displayP3_PQ_EOTF` | LinearDisplayP3 | nil | ExtendedLinearDisplayP3 | DisplayP3_PQ |
| `extendedLinearDisplayP3` | ExtendedLinearDisplayP3 | ExtendedLinearDisplayP3 | ExtendedLinearDisplayP3 | LinearDisplayP3 |
| `linearSRGB` | LinearSRGB | ExtendedLinearSRGB | ExtendedLinearSRGB | LinearSRGB |
| `extendedLinearSRGB` | ExtendedLinearSRGB | ExtendedLinearSRGB | ExtendedLinearSRGB | LinearSRGB |
| `linearGray` | LinearGray | ExtendedLinearGray | ExtendedLinearGray | LinearGray |
| `extendedLinearGray` | ExtendedLinearGray | ExtendedLinearGray | ExtendedLinearGray | LinearGray |
| `genericCMYK` | nil | nil | nil | GenericCMYK |
| `genericRGBLinear` | unnamed | unnamed | unnamed | GenericRGBLinear |
| `genericXYZ` | nil | nil | nil | GenericXYZ |
| `genericLab` | nil | nil | nil | GenericLab |
| `acescgLinear` | unnamed | unnamed | unnamed | ACESCGLinear |
| `adobeRGB1998` | unnamed | unnamed | unnamed | AdobeRGB1998 |
| `dcip3` | unnamed | unnamed | unnamed | DCIP3 |
| `itur_709` | LinearSRGB | unnamed | ExtendedLinearSRGB | ITUR_709 |
| `rommrgb` | unnamed | unnamed | unnamed | ROMMRGB |
| `itur_2020` | LinearITUR_2020 | ExtendedITUR_2020 | ExtendedLinearITUR_2020 | ITUR_2020 |
| `itur_2020_HLG` | LinearITUR_2020 | nil | ExtendedLinearITUR_2020 | ITUR_2100_HLG |
| `itur_2020_PQ_EOTF` | LinearITUR_2020 | nil | ExtendedLinearITUR_2020 | ITUR_2100_PQ |
| `extendedLinearITUR_2020` | ExtendedLinearITUR_2020 | ExtendedLinearITUR_2020 | ExtendedLinearITUR_2020 | LinearITUR_2020 |
| `coreMedia709` | unnamed | unnamed | unnamed | CoreMedia709 |
| `displayP3_PQ` | LinearDisplayP3 | nil | ExtendedLinearDisplayP3 | DisplayP3_PQ |
| `extendedDisplayP3` | ExtendedLinearDisplayP3 | ExtendedDisplayP3 | ExtendedLinearDisplayP3 | DisplayP3 |
| `extendedITUR_2020` | ExtendedLinearITUR_2020 | ExtendedITUR_2020 | ExtendedLinearITUR_2020 | ITUR_2020 |
| `itur_2020_PQ` | LinearITUR_2020 | nil | ExtendedLinearITUR_2020 | ITUR_2100_PQ |
| `itur_2020_sRGBGamma` | LinearITUR_2020 | unnamed | ExtendedLinearITUR_2020 | ITUR_2020_sRGBGamma |
| `itur_2100_HLG` | LinearITUR_2020 | nil | ExtendedLinearITUR_2020 | ITUR_2100_HLG |
| `itur_2100_PQ` | LinearITUR_2020 | nil | ExtendedLinearITUR_2020 | ITUR_2100_PQ |
| `itur_709_HLG` | LinearSRGB | nil | ExtendedLinearSRGB | ITUR_709_HLG |
| `itur_709_PQ` | LinearSRGB | nil | ExtendedLinearSRGB | ITUR_709_PQ |
| `linearDisplayP3` | LinearDisplayP3 | ExtendedLinearDisplayP3 | ExtendedLinearDisplayP3 | LinearDisplayP3 |
| `linearITUR_2020` | LinearITUR_2020 | ExtendedLinearITUR_2020 | ExtendedLinearITUR_2020 | LinearITUR_2020 |
| `sRGB` | LinearSRGB | ExtendedSRGB | ExtendedLinearSRGB | SRGB |
| `extendedSRGB` | ExtendedLinearSRGB | ExtendedSRGB | ExtendedLinearSRGB | SRGB |
| `genericGrayGamma2_2` | LinearGray | ExtendedGray | ExtendedLinearGray | GenericGrayGamma2_2 |
| `extendedGray` | ExtendedLinearGray | ExtendedGray | ExtendedLinearGray | GenericGrayGamma2_2 |
| `genericRGB` | unnamed | unnamed | unnamed | GenericRGB |
| `genericGray` | unnamed | unnamed | unnamed | GenericGray |
| `deviceRGB` | nil | nil | nil | DeviceRGB |
| `deviceGray` | nil | nil | nil | DeviceGray |
| `deviceCMYK` | nil | nil | nil | DeviceCMYK |

- V2. Standard-range copy gives the corresponding standard-range named space for all eight
  extended gray/RGB inputs, preserving linearity, and returns the input itself for the
  remaining RGB and gray inputs, including HLG and PQ
  (`standard_range_variant_1`–`6`). The six single-space
  `standard_range_variant_deviceCMYK`, `_deviceGray`, `_deviceRGB`, `_genericCMYK`,
  `_genericLab`, `_genericXYZ` give present results with the original names.
  In particular genericXYZ remains extended (`standard_range_variant_genericXYZ`).
  Base-copy is null for all 42 non-indexed inputs (`base_copy_variant_1`–`6` and
  the corresponding six single-space `base_copy_variant_*` goldens), despite its
  documented non-optional result.
- V3. The named sRGB, Display P3, BT.2020 and gray family comparisons
  (`variant_named_comparison_1_1`–`4_5`) record equality and identity with the
  appropriate named variants. Already linearized, extended, extended-linearized and
  standard-range inputs are identical to their respective copies in those families.
  Extended of linearSRGB and linearized of extendedSRGB both give extendedLinearSRGB.
- V4. ICC-recreated sRGB and Display P3 give the same named variants as the originals and
  the standard-range copy is identical to the recreated input. Base-copy is absent.
  The indexed sRGB space has no linearized, extended or extended-linearized variant,
  its standard-range copy is identical to itself, and base-copy names sRGB
  (`variant_recreated_sRGB_0`–`4`, `variant_recreated_displayP3_0`–`4`,
  `variant_recreated_indexed_0`–`4`).
  For indexed spaces over sRGB and Lab, both the base-copy result and `baseColorSpace`
  are present, equal and identical to the supplied base and to each other
  (`indexed_copy_base_srgb`, `indexed_copy_base_lab`).

ICC data
- I1. Profiles are present for all 39 named inputs and absent for the three device spaces
  (`icc_presence_1`–`6`).
- I2. Every present profile has a matching header length and signature `acsp`.
  Color signatures follow the models (RGB, GRAY, CMYK, XYZ, Lab); connection space is
  XYZ except generic CMYK and Lab, which use Lab. Version 2 is recorded for gray,
  generic CMYK, XYZ, Lab, generic RGB, genericRGBLinear, Adobe RGB, coreMedia709,
  sRGB and extendedSRGB. Other present profiles record version 4
  (`icc_header_1`–`6`). Individual lengths are in `icc_length_1`–`6`.
- I3. Repeated reads and deprecated property comparisons agree for all 42 inputs
  (`icc_repeat_1`–`6`).
- I4. Every present profile recreates a space with the same profile bytes. The extended
  nonlinear RGB and gray spaces recreate their standard-range names. All extended linear
  inputs, linearSRGB, linearGray, linearDisplayP3, linearITUR_2020 and genericLab
  recreate unnamed spaces. All extended RGB/gray inputs and genericLab recreate
  unequal spaces. The four non-extended linear named RGB/gray inputs recreate equal
  but distinct objects. Other present profiles recreate the original object.
  Extended range is lost for extended RGB/gray, retained for XYZ, and HDR tests retain
  their original results (`icc_roundtrip_1`–`6`).
  The recorded RGB representative conversions agree component by component
  (`icc_color_roundtrip_1`–`6`). The follow-up non-RGB roundtrip probes preserve
  the raw model and component count in every case. At gray level 0.4, gamma 2.2
  and extended gray both convert to [0.4, 0.4, 0.4, 1], and linear and extended
  linear gray to [0.665185, 0.665185, 0.665185, 1], with matching restored colors
  (`icc_color_roundtrip_gray`). Generic CMYK (0.2, 0.4, 0.6, 0.1) converts to
  [0.692492, 0.537545, 0.390251, 1] and generic XYZ (0.2, 0.4, 0.6) to
  [0, 0.792261, 0.88921, 1], both unchanged after recreation
  (`icc_color_roundtrip_cmyk`, `icc_color_roundtrip_xyz`). Generic Lab (50, 16, -16)
  converts to [0.534285, 0.431145, 0.574284, 1] originally and
  [0.539030, 0.429544, 0.571460, 1] after recreation (`icc_color_roundtrip_lab`).
- I5. CFData, NSData, NSMutableData and the good sRGB profile with trailing bytes
  all recreate sRGB. Empty data, prefixes of 64 and 128 bytes, missing last byte,
  zero data, NSString and NSNumber return nil (`icc_input_*`, one per input).
- I6. The deprecated initializer accepts the good CFData and refuses the empty and
  three truncated profiles (`deprecated_icc_*`).
- I7. For the tested RGB and gray pairs, the same profile bytes give equal and identical
  spaces with equal hashes. Different profile bytes give unequal spaces
  (`icc_equality`, `icc_equality_gray`).
- I8. Mutation of the source NSMutableData leaves the space's profile unchanged
  (`icc_mutation`).

Indexed spaces
- X1, X3. All tested bases except another indexed space are accepted, including extended,
  HDR, Lab, XYZ and the ICC-recreated sRGB base. The result has nil name, raw model 5,
  one component, an identical and equal base, and the original table prefix of
  three times the base component count (`indexed_base_*`).
- X2. Last values 0, 1, 254 and 255 are accepted, with sRGB table lengths 3, 6,
  765 and 768 respectively. Last 256 and -1 return nil
  (`indexed_last_0`, `indexed_last_1`, `indexed_last_254`, `indexed_last_255`,
  `indexed_last_256`, `indexed_last_negative_1`). The observed acceptance of 256
  entries resolves the documentation's ambiguity in D10.
- X4. Both base and table are absent for every non-indexed input
  (`nonindexed_base_1`–`6`, `nonindexed_table_1`–`6`).
- X5. Changing the caller's table leaves the saved table unchanged (`indexed_mutation`).
- X6. Indexed sRGB and Display P3 both report false for output, wide gamut, HDR,
  extended range and all three transfer tests, and no ICC data
  (`indexed_traits_sRGB`, `indexed_traits_displayP3`).
- X7. Same base and table gives equality and equal hash with distinct objects.
  Shorter table, changed byte, different base, and comparison to the base itself
  give inequality (`indexed_equality`).
- X8. The indices 0, 1, 2, 3, -1, 0.4, 0.5, 1.5 yield components with indices
  0, 1, 2, 2, 0, 0, 1, 2 respectively, alpha 1 throughout. This is consistent
  with rounding half up and clamping. Conversion of the recorded index 0 gives
  [0.066667, 0.211765, 0.356863, 1], and indices 1 and 2 both give
  [0.937255, 0.078431, 0.223529, 1] (`indexed_color_0`–`7`).
  With two different five-entry tables over each of sRGB and Lab, index 0 converts
  to the first table entry and every stored index from 1 through 4 converts to the
  last table entry (`indexed_conversion_srgb_table_1`, `indexed_conversion_srgb_table_2`,
  `indexed_conversion_lab_table_1`, `indexed_conversion_lab_table_2`). This first-or-last
  selection also explains the earlier three-entry conversions. For both five-entry
  bases, NaN, negative infinity and -1 are accepted with stored index 0, while
  positive infinity and 5 are accepted with stored index 4. Their converted colors
  match the respective endpoint conversions (`indexed_conversion_srgb_nan`,
  `indexed_conversion_srgb_negative_infinity`, `indexed_conversion_srgb_below_range`,
  `indexed_conversion_srgb_positive_infinity`, `indexed_conversion_srgb_above_range`,
  `indexed_conversion_lab_nan`, `indexed_conversion_lab_negative_infinity`,
  `indexed_conversion_lab_below_range`, `indexed_conversion_lab_positive_infinity`,
  `indexed_conversion_lab_above_range`). Alpha is 1 throughout these probes.
  The Lab comparison (`indexed_lab_color`) records distinct direct Lab conversions for
  the five entries but only two indexed conversion values, identical in sRGB and extended
  sRGB. Index 0 gives [0.239216, 0.231373, 0.231373, 1], indices 1–4 give
  [0.501961, 0.466667, 0.356863, 1]. Direct conversion using L = byte * 100 / 255,
  a and b = byte - 128 gives [0.233374, 0.233374, 0.233374, 1] for the first
  entry and [0.499038, 0.466071, 0.361684, 1] for the last entry. The indexed
  colors are close to those direct conversions, differing by up to 0.005842 and
  0.004821 respectively in an RGB component. The same differences occur in both
  sRGB and extended sRGB. These observations do not establish an exact general
  scaling rule for Lab table bytes.

Equality
- E1. There are 38 distinct spaces among the 42 keys. The only equal pairs with different
  keys are those within the three alias groups: displayP3_PQ_EOTF/displayP3_PQ,
  itur_2020_HLG/itur_2100_HLG, and itur_2020_PQ_EOTF/itur_2020_PQ/itur_2100_PQ
  (`named_equality_matrix`).
- E2. All recorded equal pairs and repeated lookups have equal hashes
  (`named_equality_matrix`, `repeated_lookup_1`–`6`).

## Not probed

- Conversion and drawing in the new spaces: their matrices, transfer functions and white points. The inputs
  that would settle them are ramps and primaries of each space converted to `extendedLinearSRGB`. The
  open `Float` arithmetic of CGColor.md, "Not probed", is not taken up here.
- Whether the profile of a space describes the same colors as the space throughout its
  component domain, beyond the representative RGB, gray, CMYK, Lab and XYZ colors of I4.
- A table shorter than m * (last + 1) bytes: creation would read past the caller's memory [idx], so a
  result means nothing.
- Pattern spaces as an input of the members of this area: they need the pattern initializer, which is
  outside the area.

Choices of the implementation where nothing above decides:

- `copyICCData()` gives Nashi's own profile of a named space. It has the header fields of I2 and a
  description only. The ICC container is that of
  https://www.color.org/specification/ICC.1-2022-05.pdf.
- A profile that is not one of these is accepted when its header, size and tag table are whole and
  its color signature is gray, RGB, CMYK, XYZ or Lab. The space is unnamed with that model.
  Gamut, output support, HDR, extended range and conversion are implemented for the two
  matrix and curve combinations in [EmbeddedProfiles](EmbeddedProfiles.md). Variants
  and the behavior of other profiles require recordings of those profiles.
- The variants of an unnamed variant, of a space recreated from a linear or Lab profile, and the
  profile of an unnamed variant are unimplemented.
- `CGColor` components outside 0 to 1 in an HDR space are unimplemented. For Lab see "Lab".
- Every indexed space gives false for gamut and output support, which X6 shows over sRGB and
  Display P3 only. For the gamut member this agrees with D3, which speaks of RGB spaces, and with
  the false over the wide Display P3 base. Its HDR, extended-range and transfer members give false
  over a base with neither a transfer function nor extended range, and are unimplemented over any
  other. Recording all seven members over each HDR and extended-range base would settle both
  (no public probe; see the known-gaps file).
- Conversion of an indexed color takes the first entry for index 0 and the last for any other, as
  X8 shows for tables of 3 and 5 entries. A table of 256 entries and a gray and a CMYK base would
  settle it.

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
effect of changing mutable ICC data after creation.

## Ended the process

The first oracle request reported termination when a non-indexed space's
`CGColorSpaceCopyBaseColorSpace(_:)` result was inspected. The subsequent
`base_copy_variant_1`–`6` and six single-space `base_copy_variant_*` goldens
record `present=false` for all 42 inputs. This establishes a null result for
the probed non-indexed spaces despite the non-optional declaration in D5.
The termination occurred when using that null result. The report does not
identify the terminating statement or establish which particular access
causes termination. The recreated sRGB and Display P3 probes
(`variant_recreated_sRGB_4`, `variant_recreated_displayP3_4`) record
`accepted=false`. Both current recreated probes assign the result to an optional
and guard its presence before reading properties. The recreated indexed probe (`variant_recreated_indexed_4`)
records a present sRGB base. Pattern spaces and other ICC-created non-indexed
spaces remain untested.

## Wide spaces

What `CGColor.converted(to:intent:options:)` does from and to Display P3, BT.2020, BT.709, their
extended and linear forms, and generic XYZ. A color is decoded by its space's curve, taken to linear
sRGB, taken to the destination's primaries and encoded by the destination's curve.

Published colorimetry
- BT.2020 and BT.709 primaries with D65: ITU-R BT.2087, https://www.itu.int/rec/R-REC-BT.2087.
  Display P3: https://www.w3.org/TR/css-color-4/.
- Generic XYZ is taken relative to D50, the profile connection space of ICC.1, and adapted to D65 by
  the Bradford transform of its Annex E, https://www.color.org/specification/ICC.1-2022-05.pdf. The
  luminance weights of the gray conversions are the same D50 row.

Curves, each read from the goldens of `icc_color_roundtrip_*`, components (0.2, 0.4, 0.6) to sRGB
- Display P3 and `itur_2020_sRGBGamma` use the sRGB curve (`icc_color_roundtrip_1`, `_4`).
- `itur_709` and `itur_2020`, with its extended form, use the pure power 2.4 of the display curve of
  ITU-R BT.1886 (https://www.itu.int/rec/R-REC-BT.1886), not the camera curve of BT.709 and BT.2020:
  `itur_709` gives [0.156, 0.367, 0.578], which is 1.055 x - 0.055 (`icc_color_roundtrip_3`, `_4`).
- `coreMedia709` uses the power 502/256, 1.961 as a version 2 ICC curve holds it
  (`icc_color_roundtrip_4`).
- The linear forms and XYZ have no curve (`icc_color_roundtrip_xyz`, `_5`).

The unnamed variants of `itur_709`, `coreMedia709` and `itur_2020_sRGBGamma` take their space's
primaries, and its curve unless linearized. A space with a unit range clips; an extended one does not.

Not probed, with the choice made
- A conversion into any of these spaces but Display P3. The target applies the inverse matrix and
  curve. Converting sRGB primaries, white and (0.2, 0.4, 0.6) into each would settle it.
- Negative and above-one components of the extended forms with a power curve. The target mirrors
  the power for negative values, as the sRGB curve is mirrored. Components -0.5 and 1.5 of
  `extendedITUR_2020` and of the extended `itur_709` and `coreMedia709` would settle it.
- The unnamed variants. Converting (0.2, 0.4, 0.6) from each to sRGB would settle it.
- NaN, infinite and very large components in these spaces. The target's arithmetic carries them;
  an infinity can become NaN in a matrix. The inputs of U28 and U31 from each space would settle it.
- Indexed spaces over generic XYZ: the scale of a table byte. The target traps.
- Image drawing from samples in these spaces. As Display P3 and half-float samples do
  (`UIKit/UIGraphicsImageRenderer.md`, U33), the premultiplied samples convert by the decoding,
  primaries and encoding above, then stay within alpha; a float sample of 32 bits is read within
  0 to 1 first. Drawing a one-pixel image of (0.2, 0.4, 0.6), opaque and half transparent, from each
  space into an sRGB bitmap would settle it.
- Image drawing from generic XYZ samples, and 8-bit bitmap contexts in BT.2020, BT.709, linear,
  extended or XYZ spaces: the target traps (`docs/known-gaps/CoreGraphics/ColorSpaces.md`).

## Lab

What a color in generic Lab, in a space recreated from its profile, and an indexed color over
generic Lab convert to. The rules below are inferred from the goldens; no documentation gives them.

Components
- A generic Lab color keeps L within 0 to 100 and a and b within -128 to 128: a value beyond, an
  infinity included, is stored as the nearer end (`lab_lightness_range`, `lab_chroma_range`,
  `lab_nonfinite_components`). 128 is kept, above the 127 that a table byte reaches.
- NaN is stored as given, and then all three converted components are NaN, alpha staying 1
  (`lab_nonfinite_components`).
- A converted color outside 0 to 1 is clipped in sRGB and kept in extended sRGB (`lab_chroma_range`).

Conversion to sRGB and extended sRGB
- L*a*b* is inverted by the CIE 1976 formulas to XYZ relative to the white, which goes to linear sRGB
  by the colorants of the sRGB profile of IEC 61966-2-1 (red 0.436066, 0.222488, 0.013916; green
  0.385147, 0.716873, 0.097076; blue 0.143066, 0.060608, 0.714096, as s15Fixed16 numbers of
  https://www.color.org/specification/ICC.1-2022-05.pdf), scaled so that the white gives (1, 1, 1),
  and then through the sRGB curve.
- Generic Lab converts a stored a or b as that value times 255/256. All six colors of
  `indexed_lab_color` and `icc_color_roundtrip_lab` agree within the six recorded decimals.
- A space recreated from the profile of generic Lab converts them as a + 0.5 and b + 0.5
  (`icc_color_roundtrip_lab`, one color).

Indexed colors over generic Lab
- The entry's bytes are read as L = byte * 100 / 255 and a, b = byte - 127.5, converted as above
  without the factor 255/256, clipped to 0 to 1 and rounded to bytes. The result is the same in sRGB
  and extended sRGB (`indexed_lab_color`, `indexed_conversion_lab_*`).
- This gives 17 of the 18 recorded channels. In `indexed_conversion_lab_table_2`, entry (88, 118, 140)
  gives a red of 71.4 bytes and the oracle records 72; no rule found explains it.

Not probed, with the choice made
- Components of a recreated Lab space outside L 0 to 100 and a, b -128 to 127, NaN and infinities
  among them. The target traps. The inputs of `lab_chroma_range`, `lab_lightness_range` and
  `lab_nonfinite_components` from a recreated space would settle it.
- A second color of a recreated Lab space, to separate its a + 0.5 from other readings. Not verified
  against the oracle. Components and conversions to sRGB and extended sRGB of (25, -60, 40),
  (75, 0, 0) and (50, -100, 100) from it, beside the same from the named space, would settle it.
- The byte rounding of indexed Lab colors, which entry (88, 118, 140) above leaves open. Not
  verified against the oracle. A 256-entry table that steps L, a and b one byte at a time, each
  apart, around it, with far out-of-gamut entries such as (128, 255, 0) and (128, 0, 255),
  converted to sRGB and extended sRGB, would settle it.
- Lab colors converted into other spaces than sRGB and extended sRGB. The target continues from
  linear sRGB as for other sources. Indexed Lab colors into other spaces trap. Converting both
  into Display P3, linear sRGB, gray and generic RGB, and an out-of-gamut entry into extended sRGB,
  would settle it.
- Indexed colors over a recreated Lab space: the target traps. Converting one entry would settle it.
