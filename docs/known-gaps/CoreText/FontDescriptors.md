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
  `kCTFontFeaturesAttribute` and `kCTFontFeatureSettingsAttribute` are declared; no feature is applied.

## Other

- `CTFontDescriptorCopyLocalizedAttribute`: its language out-parameter is a pointer to `Unmanaged<CFString>?`
  (https://developer.apple.com/documentation/coretext/ctfontdescriptorcopylocalizedattribute(_:_:_:)), which cannot
  be written while `CFString` is `String`.
- Matching with a progress handler: `CTFontDescriptorMatchFontDescriptorsWithProgressHandler`,
  `CTFontDescriptorMatchingState` and its parameter keys; downloading fonts.
- The enumerations `CTFontFormat` and `CTFontPriority`, the values of the `format` and `priority` attributes.
- `CTFontCopyAttribute`, `CTFontCopyAvailableTables`, `CTFontGetMatrix`, `CTFontCreateWithNameAndOptions`,
  `CTFontCreateWithFontDescriptorAndOptions`.

## Public probes left failing

- `copy_attribute_each_key_named_japanese`: it reads `kCTFontLanguagesAttribute` and `kCTFontFeaturesAttribute`,
  which trap. Features are a gap above; the rule for a face's languages is in no source.
- `character_set_of_japanese`: the oracle's set of `BIZUDGothic-Regular` has four BMP points more than the `cmap` and
  the separators give; the probe now records the whole set so that they can be named.
- `font_with_cascade_list_and_orientation`: it makes fonts with the vertical orientation, whose ascent follows no
  known rule, so making the font traps.
