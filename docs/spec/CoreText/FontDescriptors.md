<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/FontDescriptors

Spec memo for `CTFontDescriptor` (creation, copies, matching, equality, attributes read back), for the symbolic
traits and the other traits, and for the functions of `CTFont` that lead to and from a descriptor or give the
font's glyph count, character set and tables. Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-23): written from the documentation. The oracle has not run for this area.

## Sources

Read 2026-12-23, at most one page per second, the reference pages as their DocC data. `CT` is
`https://developer.apple.com/documentation/coretext`, `CF` is `https://developer.apple.com/documentation/corefoundation`.

| Tag | Page |
|---|---|
| [desc] | CT/ctfontdescriptor |
| [new] | CT/ctfontdescriptorcreatewithnameandsize(_:_:), …createwithattributes(_:) |
| [copy] | CT/ctfontdescriptorcreatecopywithattributes(_:_:), …withfamily(_:_:), …withsymbolictraits(_:_:_:) |
| [match] | CT/ctfontdescriptorcreatematchingfontdescriptors(_:_:), …matchingfontdescriptor(_:_:) |
| [read] | CT/ctfontdescriptorcopyattributes(_:), …copyattribute(_:_:), …gettypeid() |
| [keys] | CT/font-attributes and the page of each key, CT/kctfont…attribute |
| [traitkeys] | CT/font-traits, CT/kctfontsymbolictrait, …weighttrait, …widthtrait, …slanttrait |
| [sym] | CT/ctfontsymbolictraits and its member pages |
| [class] | CT/ctfontstylisticclass and its member pages, CT/kctfontclassmaskshift |
| [mkfont] | CT/ctfontcreatewithfontdescriptor(_:_:_:), CT/ctfontcopyfontdescriptor(_:) |
| [traits] | CT/ctfontgetsymbolictraits(_:), CT/ctfontcopytraits(_:) |
| [related] | CT/ctfontcreatecopywithsymbolictraits(_:_:_:_:_:), CT/ctfontcreatecopywithfamily(_:_:_:_:) |
| [data] | CT/ctfontgetglyphcount(_:), CT/ctfontcopycharacterset(_:), CT/ctfontcopytable(_:_:_:) |
| [tags] | CT/ctfonttabletag and the page of each constant, CT/ctfonttableoptions and its members |
| [CFset] | CF/cfset, CF/cfcharacterset |
| [Guide] | https://developer.apple.com/library/archive/documentation/StringsTextFonts/Conceptual/CoreText_Programming/FontOperations/FontOperations.html |

## Scope and declarations

Entries of area `CoreText/FontDescriptors` in `api-docs/CoreText.json`:

- `CTFontDescriptor`, whole, with `Equatable` and `Hashable` [desc]; its entry moved here from
  [FontMetrics](FontMetrics.md), and keeps that compile probe.
- Ten functions of the descriptor and nine of `CTFont`.
- The 24 attribute keys, the four trait keys, `kCTFontClassMaskShift`.
- `CTFontSymbolicTraits` and `CTFontStylisticClass`, whole, with the deprecated names of each [sym] [class].
- `CTFontTableTag` (a `FourCharCode` [tags]) with its 56 constants, `CTFontTableOptions` (its member
  `excludeSynthetic` is unavailable in iOS, "What the oracle's build refused").
- `CFSet` and `CFCharacterSet`, which the signatures name. Both are toll-free bridged with `NSSet` and
  `NSCharacterSet` [CFset] and are declared as aliases of those classes, as `CFArray` is
  ([LineMeasure](LineMeasure.md), "Core Foundation types"). No other area owns them yet.

`CFDictionary` is `CoreGraphics`' reference type bridged with `NSDictionary` (ADR-0306): code writes
`dictionary as CFDictionary` and reads a result through `as NSDictionary` or `as? [String: Any]`.
`CFData` is `CoreGraphics`'.

What is left out is in [the gaps file](../../known-gaps/CoreText/FontDescriptors.md): variations, features,
matching with a progress handler, localized attributes, the format and priority enumerations.

## Documented behavior

The descriptor
- D1. A descriptor is a dictionary of attributes (name, point size, variation and others) that may specify a font
  completely or only in part; for a partial one the system picks the best match [desc].
- D2. `CreateWithNameAndSize` takes a PostScript name and a size; size 0 leaves the size attribute out [new].
- D3. `CreateWithAttributes` keeps the given attributes, also arbitrary ones. Unknown attributes are ignored when a
  font is made and may be lost on the way from descriptor to font and back [new].
- D4. `CreateCopyWithAttributes` gives the original's attributes with the given ones added; where both have a key
  the new value wins [copy].
- D5. `CreateCopyWithFamily` gives a descriptor of the given family with the original's traits, nil when the system
  has no matching one [copy].
- D6. `CreateCopyWithSymbolicTraits` takes a value and a mask: the bits of the mask are taken from the value, the
  others from the original, so traits can be added and removed. The result is in the same family, nil when there is
  none [copy].
- D7. `CreateMatchingFontDescriptors` gives the normalized descriptors (those of existing fonts) that match the
  descriptor's attributes; a normalized argument gives an array of itself only. The set names attribute keys that a
  result must match exactly; it may be nil. `CreateMatchingFontDescriptor` gives the one preferred by the
  system, possibly the argument in normalized form. Both results are optional [match].
- D8. `CopyAttributes` gives the fewest attributes that specify the descriptor fully; `CopyAttribute` the value
  under a key, nil when absent [read]. `GetTypeID` is the type's identifier [read].

Attributes [keys]
- D9. Value types: `URL` a `CFURL`; `name` (PostScript), `displayName` (mostly the full name), `familyName`,
  `styleName` strings; `traits`, `variation` dictionaries; `size`, `fixedAdvance`, `baselineAdjust` numbers;
  `matrix` a `CFData` holding a `CGAffineTransform`; `cascadeList` an array of descriptors; `characterSet` a
  character set, which restricts the font to a subset of its characters; `languages` an array of language tags;
  `macintoshEncodings` a bit field; `features`, `featureSettings` arrays of dictionaries; `orientation`, `format`,
  `registrationScope`, `priority` integers; `enabled`, `downloadable`, `downloaded` Booleans.
- D10. Defaults: an unspecified name (and display name) is Helvetica, or the cascade list where that is missing; an
  unspecified size makes a font of 12; an unspecified matrix is the identity.
- D11. Registration scope, priority and enabled are absent on a descriptor of no registered font.

Traits
- D12. Under `traits` the symbolic trait value is a number; weight, width and slant are numbers from -1 to 1. 0 is
  regular or medium weight, normal spacing, upright; negative width is condensed; slant 1 is 30 degrees clockwise
  [traitkeys].
- D13. The symbolic traits are a bit set whose lower 16 bits describe the typeface and upper 16 bits the appearance
  [sym]. The stylistic class sits in the top four bits, under `traitClassMask`, shifted by
  `kCTFontClassMaskShift`; its values follow the font classes of the `OS/2` table [class].
- D14. `CTFontGetSymbolicTraits` equals the symbolic value of the traits dictionary; `CTFontCopyTraits` gives that
  dictionary [traits].

Fonts
- D15. `CTFontCreateWithFontDescriptor` always gives a best match, with defaults for what is unspecified. A size
  other than 0 and a matrix other than nil override the descriptor's; size 0 with no size in the descriptor is 12
  [mkfont] [Guide].
- D16. `CTFontCopyFontDescriptor` gives the normalized descriptor of the font, enough to make the font again
  [mkfont].
- D17. The copies with symbolic traits or with a family keep the original's size for size 0 and its matrix for nil,
  and give nil when the family has no such font; the family copy keeps the traits [related] [Guide].
- D18. `CTFontGetGlyphCount` is the number of glyphs of the font. `CTFontCopyCharacterSet` covers what the font's
  Unicode `cmap` maps. `CTFontCopyTable` gives the data of a table, nil allowed [data].

No page read states a raw value of a trait or class, the text of a key, or the number of a table tag. None follows
from a rule in the documentation, so each domain must be recorded whole: the `rawValue` of the 20
`CTFontSymbolicTraits` and 20 `CTFontStylisticClass` names, `kCTFontClassMaskShift`, the 28 key strings, the 56 tag
constants and `excludeSynthetic`.

## Rules for the probes

- At most eighty public probes. The ten compile probes that the entries name count among them; one of them exists already.
- Test fonts of `conformance/fonts/` only, come to as in [LineMeasure](LineMeasure.md), "How a probe comes to a test
  font". Check the PostScript name of a font before recording anything else of it.
- A probe lists no installed font but the test fonts. Match only descriptors that name a test font or its family. Of
  a result that may be another font (unknown name, empty descriptor, unmatched attribute) record only whether it is
  nil, whether it is one of the test fonts, and its size; never its name, a count of installed fonts or a list.
- Record a URL as its last path component, a character set as membership of chosen code points (and, for a test
  font, its count over a stated range), a table as its length and a checksum with a few leading bytes, never a whole
  table. Compare descriptors by their attributes key by key, not by description.
- Calls with a wrong value type or a table the font lacks may end the process: one input per probe.

## Unspecified: confirm with a probe

Domains
- U1. The raw values of all symbolic traits and their deprecated names (which bit or bits each sets; whether
  a deprecated name equals its `trait` namesake), of the classes (value in the top four bits, or unshifted 0 to
  15), and `kCTFontClassMaskShift`. `init(rawValue:)` of a bit no name has keeps it.
- U2. The text of the 24 attribute keys and 4 trait keys.
- U3. The numbers of the 56 table tags: the four bytes of the table's name (padded with a space for `CFF`, `cvt`),
  letter case as the constant spells it or as the table is spelled. `excludeSynthetic.rawValue`.

Creation and reading back
- U4. `CreateWithNameAndSize("BIZUDGothic-Regular", 20)`: which keys `CopyAttributes` holds (name and size only, or
  more); size 0, -1 and 12.5: whether the size key is present and its value.
- U5. `CopyAttribute` on such a descriptor for each of the 24 keys: present or nil, the type and the value
  (family, style, display name, URL, traits, format, scope, priority, enabled, matrix, languages, character set,
  features). Whether reading derives from the matched font or only from what was put in.
- U6. The same with an unknown key and with the key of a custom attribute put in (D3): kept and returned, or nil.
- U7. `CreateWithAttributes` with an empty dictionary; with family only; family and style `Bold`; family and
  symbolic traits; a number for size given as `Int` and as `Double`: the attributes read back are those given.
- U8. A wrong type (size as a string, traits as a number): ignored, kept, or end of the process.

Copies
- U9. D4: adding a size and a name to a descriptor; adding a `traits` dictionary with one key: whether it replaces
  the old dictionary or merges. Adding an empty dictionary: equal to the original or not. The original is unchanged.
- U10. `CreateCopyWithFamily` from a BIZ regular and bold descriptor to `Liberation Sans` and back: the name of the
  result, whether size survives, and what an unknown family and the own family give. From a name-only descriptor.
- U11. `CreateCopyWithSymbolicTraits` on BIZ and Liberation: bold added, bold removed, mask 0, italic (no italic
  test face) with value set and cleared, bold and italic together, a mask bit outside the value: nil or which font,
  and which attributes the result holds.

Matching
- U12. `CreateMatchingFontDescriptor` and `…Descriptors` for name, for family only (the number and order of the
  results, for the test family), for family and bold, for a name not registered, and for a registered test name with
  another family: nil, empty, a fallback or the font. The attributes a result holds. A mandatory set with a key the
  descriptor lacks, with the family key, with an unmatched value.
- U13. Whether a matched result equals `CTFontCopyFontDescriptor` of the font of that name.

Equality
- U14. `==` and hash of descriptors: two made alike; name against family and style naming one face; a size present
  against absent; a descriptor and its normalized match; a descriptor and `CTFontCopyFontDescriptor` of its font.
  Also `CFGetTypeID` against `CTFontDescriptorGetTypeID()` (the number itself is not recorded).

Fonts
- U15. `CTFontCreateWithFontDescriptor` with: size 0 and a sized descriptor, a given size over it, neither (12),
  negative size; by name, by family only (which face), by family and style `Bold`, by family and symbolic bold, by
  traits weight 0.4; with a name not found (whether a test font can come back); an empty descriptor.
- U16. A matrix in the descriptor, one given to the call, both: the font's ascent and an advance. The translation.
- U17. A `characterSet`, `fixedAdvance`, `cascadeList` or `orientation` in the descriptor: advances, glyph lookup of
  a restricted character, and the character set of the font.
- U18. `CTFontCopyFontDescriptor` of a font made by name, at sizes 12 and 20, and with a matrix: keys held and
  values; whether size and matrix are included; whether a font made from it is equal to the first.
- U19. `CTFontCreateCopyWithAttributes` with a descriptor (another face, size in the descriptor against the size
  argument of 0 and of 16): which wins.

Traits
- U20. `CTFontGetSymbolicTraits` and `CTFontCopyTraits` for the four test faces: the bits (bold, class bits, others)
  and weight, width, slant; the keys of the dictionary and whether others than the four occur.
- U21. `CTFontCreateCopyWithSymbolicTraits` and `…WithFamily` as U10 and U11, with size 0 and 30, on a font with a
  matrix; whether the result of a mask of 0 equals the original.

Font data
- U22. `CTFontGetGlyphCount`: that of `maxp` (2620 Liberation, 13932 BIZ, [FontMetrics](FontMetrics.md)) or less.
- U23. `CTFontCopyCharacterSet`: membership of `A`, U+00E9, U+3042, U+2000B, controls, U+2028, U+00AD, U+FFFF; the
  size over the BMP and the planes; agreement with `CTFontGetGlyphsForCharacters` on the controls, which that call
  answers with the space glyph in places.
- U24. `CTFontCopyTable` for `head`, `maxp`, `name`, `OS/2`, `cmap`, a table the font lacks (`CFF`, `morx`), tag 0:
  the bytes (equal to the file's), or nil; with `excludeSynthetic` the same or not.

## What the oracle's build refused

`CTFontTableOptions.excludeSynthetic` is marked unavailable in iOS by the compiler, although the pages give it an
iOS version. Its `api-docs` entry is corrected (no iOS availability, no compile probe) and no probe names it, so
its raw value in U3 and its effect in U24 are not observed.

## Ended the process

- `CTFontCreateWithFontDescriptor` on a descriptor whose `traits` attribute is a number instead of a dictionary
  (name `LiberationSans`, size argument 14) raised `NSInvalidArgumentException`. Precondition: the value under
  `kCTFontTraitsAttribute` is a dictionary. `attributes_traits_as_number` reads the attribute back from such a
  descriptor and makes a font from the nearest input, a traits dictionary.

## Unstable on the oracle

Reading each of the 24 keys of a descriptor made from `BIZUDGothic-Regular` and size 20 did not record the same in
three runs (which key differed is not known). `copy_attribute_each_key_named_japanese` sorts the languages and
records only the count of the feature arrays.

## Not probed

- Variations and features (no test font has axes), downloadable and system fonts, collections, color glyphs.
- The stylistic class of a font beyond what the test faces' `OS/2` tables hold.
- A trait copy to an italic face that exists: needs an italic test font.
