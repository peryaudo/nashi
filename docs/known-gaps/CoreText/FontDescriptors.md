<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreText/FontDescriptors

Documented API beside the area that has neither an entry nor a declaration. Read from
https://developer.apple.com/documentation/coretext/ctfontdescriptor and
https://developer.apple.com/documentation/coretext/ctfont on 2026-12-23.

## Variations

- `CTFontDescriptorCreateCopyWithVariation`
  (https://developer.apple.com/documentation/coretext/ctfontdescriptorcreatecopywithvariation(_:_:_:)),
  `CTFontCopyVariationAxes`, `CTFontCopyVariation` and the variation axis dictionary keys. The key
  `kCTFontVariationAttribute` is declared; no variation is applied. No test font has axes.

## Features

- `CTFontDescriptorCreateCopyWithFeature`
  (https://developer.apple.com/documentation/coretext/ctfontdescriptorcreatecopywithfeature(_:_:_:)),
  `CTFontCopyFeatures`, `CTFontCopyFeatureSettings` and the font feature constants. The keys
  `kCTFontFeaturesAttribute` and `kCTFontFeatureSettingsAttribute` are declared; no feature is applied, and reading
  the features of a face traps.

## Other

- `CTFontDescriptorCopyLocalizedAttribute`: its language out-parameter is a pointer to `Unmanaged<CFString>?`
  (https://developer.apple.com/documentation/coretext/ctfontdescriptorcopylocalizedattribute(_:_:_:)), which cannot
  be written while `CFString` is `String`.
- Matching with a progress handler: `CTFontDescriptorMatchFontDescriptorsWithProgressHandler`,
  `CTFontDescriptorMatchingState` and its parameter keys; downloading fonts.
- The enumerations `CTFontFormat` and `CTFontPriority`, the values of the `format` and `priority` attributes.
- `CTFontCopyAttribute`, `CTFontCopyAvailableTables`, `CTFontGetMatrix`, `CTFontCreateWithNameAndOptions`,
  `CTFontCreateWithFontDescriptorAndOptions`.

## Languages

- Reading `kCTFontLanguagesAttribute` (https://developer.apple.com/documentation/coretext/kctfontlanguagesattribute)
  traps, naming the key. It is a rare input whose recordings no rule explains (PROMPT.md §7.6): a face's list follows
  from what its `cmap` maps, but the code points each language needs are in no source and only partly recorded.

## Attributes not applied

- Making a font from a descriptor with features, feature settings, variation, baseline adjust or languages traps,
  as does one whose face only a URL or a display name picks.

## Public probes left failing

`copy_attribute_each_key_named_japanese` fails and keeps its golden: its first call reads the languages, which
traps, so the run judges none of its records.

What the oracle records:

| Record | Answer |
|---|---|
| `BIZUDGothic-Regular`, size 20: languages | present, 224 entries, `en` twice and `ja` three times; the same for the name alone |
| the same: features | present, 13 entries |
| family `Liberation Sans`: languages | present, 251 entries, none twice; the same for a rebuilt `LiberationSans` |
| the same: features | present, 4 entries |
| copy without the `OS/2` Unicode ranges, code page ranges or both; with Japanese name records; without `GSUB`, `GPOS` | the 251 |
| copy mapping ASCII / the basic Latin letters only | 58 entries each |
| copy mapping every letter and mark of planes 0 to 2 | 317 entries |
| copy mapping the Russian letters / Greek letters / kana only | `bg`, `myv`, `ru` / `el` / none |
| copy without U+0041 | nothing dropped or added |
| copy without U+00DF, U+00E9, U+010D, U+0151, U+0259, U+03B1, U+0451, U+0456 or U+05D0 | some dropped (1 to about 80), none added |

Its other keys: the features are a gap above and trap too. The 22 keys but languages and features of a name and
size are read by `name_and_size_attributes`, and those of the family by `copy_attribute_each_key_family`; those two
probes are where their agreement is judged, and Nashi passes both. They are the only probe records of those keys:
none of `copy_attribute_each_key_named_japanese` itself is judged.

- Review finding open, not verified against the oracle: `Sources/CoreText/CTFontTraits.swift`:273: CTFontGetSymbolicTraits of a font made with kCTFontOrientationAttribute set to vertical: Nashi answers with the face's traits, without the vertical bit.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTFont.swift`:75: Line layout of characters the default font lacks (Japanese) with a bold or bold italic default font made from symbolic traits: Nashi serves them from the regular fallback face.
- Review finding open, not verified against the oracle: `Sources/CoreText/CTFont.swift`:34: Ascent, descent, leading and advances of a font whose matrix has a = 0 and d = 0 other than (0, -1, 1, 0), for example the zero matrix: Nashi answers 0.
