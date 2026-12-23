<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreText/FontDescriptors

Spec memo for `CTFontDescriptor` (creation, copies, matching, equality, attributes read back), for the symbolic
traits and the other traits, and for the functions of `CTFont` that lead to and from a descriptor or give the
font's glyph count, character set and tables. Documentation statements are own-words summaries of the cited pages.

State of this memo (2026-12-23): written from the documentation and the goldens of this area.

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

## Observed

Probes are of `CoreText/FontDescriptors`. "Unspecified" items below name what stays open.

Domains
- U1. The symbolic traits are italic 1, bold 2, expanded 32, condensed 64, mono space 1024, vertical 2048, UI
  optimized 4096, color glyphs 8192, composite 16384, class mask `0xF0000000`; each deprecated name equals its
  namesake (`symbolic_trait_raw_values`). A class is its number in the top four bits, `kCTFontClassMaskShift` 28
  (`stylistic_class_raw_values`). Unnamed bits are kept (`option_set_unnamed_bits`).
- U2. The key texts are those `attribute_key_strings` records; the width trait is `NSCTFontProportionTrait`.
- U3. A tag is the four bytes of the table's name as the constant spells it, `CFF` and `cvt` padded with a space,
  `OS2` being `OS/2` (`table_tag_values`).

Creation and reading back
- U4. Name and size only; a size of 0 or -1 leaves the size out (`name_and_size_attributes`,
  `name_and_size_boundary_sizes`).
- U5. `CopyAttributes` holds what was put in. `CopyAttribute` adds, from the face the descriptor stands for, name,
  display name (the full name), family, style, URL, traits, character set, format 2, registration scope 0, priority
  60000, enabled true, downloadable and downloaded false; size, matrix, variation, cascade list, baseline adjust,
  Macintosh encodings, feature settings, fixed advance and orientation stay absent
  (`copy_attribute_each_key_family`, `copy_attribute_each_key_named_japanese`). A family alone stands for its
  regular face. The rules for the languages and the features are not established. The languages follow from what the
  `cmap` maps: clearing the `OS/2` Unicode and code page ranges, changing the name table's language and hiding the
  layout tables leave the list as it is; a copy mapping only the basic Latin letters, the Russian letters or the Greek
  block lists only languages of those, one mapping only kana lists none. Taking away one of nine of the ten letters
  tried drops some languages and adds none; taking away U+0041 changes nothing
  (`copy_attribute_each_key_named_japanese`).
- U6. A custom attribute is kept and returned, an unknown key is nil, and the descriptor of a font drops the custom
  one (`unknown_and_custom_attribute_keys`).
- U7. The given attributes are read back (`attributes_empty_dictionary`, `attributes_family_only`,
  `attributes_family_and_style`, `attributes_family_and_symbolic_traits`, `attributes_size_int_and_double`).
- U8. A size given as a string is kept and ignored by the font; traits given as a number are kept and read back
  (`attributes_size_as_string`, `attributes_traits_as_number`). A name decides the face over symbolic traits beside
  it (`attributes_traits_as_number`).

Copies
- U9. An added key replaces the old value, a `traits` dictionary whole; adding nothing gives an equal descriptor
  (`copy_adds_size_and_name`, `copy_replaces_traits_dictionary`, `copy_with_empty_dictionary`).
- U10. A family copy is the name of the face of that family with the same bold and italic; the size is dropped. An
  unknown family gives nil (`family_copy_*`).
- U11. A symbolic-trait copy is the name and the size, of the face whose bold and italic take the masked bits from the
  value; nil without such a face. Bits of the value outside the mask are ignored. With mask 0 the original keeps its
  attributes and gets a `traits` dictionary holding the value (`traits_copy_*`).

Matching
- U12. A match holds the name alone; the size is dropped. A family gives its regular face, and the list regular
  before bold. A name not registered, a family the name does not belong to and an unmatched mandatory style give nil.
  A mandatory key the descriptor lacks is ignored. An empty descriptor matches a font that is no test font and has no
  size (`match_*`).
  A mandatory size changes nothing: the match still holds the name alone (`match_mandatory_family_key`).
- U13. It does not equal the font's descriptor, which has a size (`match_against_font_descriptor`).

Equality
- U14. Descriptors are equal when their attributes are (`equality_*`). The type identifier is the descriptor's and
  not the font's (`descriptor_type_identifier`).

Fonts
- U15. The call's size, else the descriptor's, else 12; a negative size on an unsized descriptor gives 12. A name not
  found and an empty descriptor give a font that is no test font (`font_from_*`, `font_default_and_negative_size`).
  So does a family with a style it has no face of; a weight no face has gives the nearest one
  (`font_from_family_and_weight_trait`).
  A family without the asked symbolic trait gives its face with most of them: italic the regular face, bold italic the
  bold one (`font_from_family_and_symbolic_bold`). With no name or family, a symbolic bold trait gives
  `LiberationSans-Bold`, not the monospaced `BIZUDGothic-Bold`; a weight trait or a style alone gives the default
  font, whose symbolic traits are the sans serif class. Italic alone, which no registered face has, gives the italic
  default font; monospace alone gives `BIZUDGothic-Regular`, with bold `BIZUDGothic-Bold`
  (`font_from_empty_descriptor`).
- U16. The call's matrix replaces the descriptor's; translation has no effect; `a` scales advances and `d` the
  ascent, also with a slant `c` (`font_matrix_from_call_and_descriptor`, `font_descriptor_with_matrix_round_trip`).
  With `b` = 0.5 the same holds; with the quarter turn (0, -1, 1, 0) ascent, descent and advance are 0
  (`font_matrix_from_call_and_descriptor`).
- U17. A character set restricts glyph lookup and the font's character set; a fixed advance is each glyph's advance
  as stated, not scaled (`font_with_character_set_attribute`, `font_with_fixed_advance_attribute`). A cascade list
  changes neither lookup nor set (`font_with_character_set_attribute`). With orientation 2 ascent and descent are each
  half the width of the `head` box, leading is 0, the bounding box stays, default advances are the vertical ones and
  horizontal ones can still be asked for (`font_with_cascade_list_and_orientation`).
- U18. The descriptor of a font holds name and size, and the matrix as data when it is not the identity
  (`font_descriptor_of_named_font_sizes`, `font_descriptor_with_matrix_round_trip`).
- U19. The descriptor's face wins; its size counts only when the size argument is 0
  (`font_copy_attributes_with_descriptor`).

Traits
- U20. The four test faces have bold by face, mono space for BIZ, class 8 for Liberation, weight 0 or 0.4, width and
  slant 0 (`symbolic_traits_of_test_faces`, `traits_dictionary_of_test_faces`). Nashi reads these from `OS/2`
  (selection, class, weight 400 or 700, width 5) and `post`.
- U21. A symbolic copy keeps the matrix and size 0 and gives nil without a face; a mask of 0 gives an equal font. A
  family copy without a matrix has **none**: the original's is dropped, which contradicts D17
  (`font_symbolic_copy_bold`, `font_symbolic_copy_missing_and_empty`, `font_family_copy_with_matrix`).

Font data
- U22. The counts are those of `maxp` (`glyph_counts_of_test_faces`).
- U23. The set holds what the `cmap` maps, its variation selectors, tab, the line breaks and the separators. Where
  U+002D is mapped it holds U+2010 and U+2011, also with U+2010 unmapped, and without both U+002D and U+2010 neither.
  Where U+003A is mapped it holds U+A789. Where U+200B is mapped it holds U+2060 and U+FEFF; U+200C to U+200F play no
  part (`character_set_of_japanese`, `character_set_of_liberation`, `character_set_against_glyph_lookup`).
- U24. The tables are the file's bytes; a table the font lacks and tag 0 give nil (`table_bytes_of_common_tags`,
  `table_cmap_and_absent_tags`).

## Unspecified: confirm with a probe

- The features of a face, and for each language the code points it needs: the goldens show them only for a few
  inputs. Nashi traps on reading either; the languages are a rare input no rule explains (PROMPT.md §7.6), and
  `copy_attribute_each_key_named_japanese` stays failing with its golden (the gaps file).
- Whether U+2010 without U+002D brings U+2011: Nashi adds nothing. Glyph lookup of the unmapped members, which
  Nashi leaves unmapped.
- Other metrics, glyph rectangles and outlines, a matrix and text layout of a vertically oriented font: Nashi traps.
- Which registered face symbolic traits alone choose among several with as many other traits: Nashi takes the lowest
  PostScript name. A bold trait that no registered face has: Nashi takes the bold default font, as for italic. The
  descriptor of a bold or italic default font: Nashi traps.
- A name beside a family or style it does not belong to, when a font is made: Nashi lets the name decide, as it does
  over traits.
- A font made with features, feature settings, variation, baseline adjust or languages, or with a URL or display name
  and no name or family: Nashi does not apply these and traps.
- The weight trait of weight classes but 400 and 700, the width trait of width classes but 5, slant of a slanted face.
- Full or family names under the name attribute and traits beside a name in matching; a style or traits that no face
  of a family has, without a mandatory key, in matching and reading back; other attributes on a matched or copied
  descriptor. Nashi traps on these.
- Text layout with a character set, a fixed advance or a cascade list: Nashi traps.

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
three runs (which key differed is not known). `name_and_size_attributes` now reads 22 of the keys of that
descriptor; `copy_attribute_each_key_named_japanese` reads the languages (sorted) and the count of the features, of
it and of a descriptor of the family `Liberation Sans`.

## Where later observations are recorded

The set holds at most eighty public probes, so these share a probe with a neighbouring behaviour:

- U5: languages and features in `copy_attribute_each_key_named_japanese`; the 22 other keys of a name and size in
  `name_and_size_attributes`, of a family in `copy_attribute_each_key_family`.
- U17: a cascade list in `font_with_character_set_attribute`; the vertical orientation (metrics, bounding box and
  advances of the four faces at 12 and 20) in `font_with_cascade_list_and_orientation`.
- U21: a bold copy of a font with the matrix a=2, d=3 and a nil matrix in `font_symbolic_copy_bold`.
- U23: the whole set of each test face, as ranges by block of 4096 code points over planes 0 to 2 and the start of
  plane 14, in `character_set_of_liberation` and `character_set_of_japanese`.
- U23, points the `cmap` does not map: the same two probes register copies of the regular faces under other names,
  their `cmap` rebuilt as one format 12 subtable, and record membership of U+003A, U+200B, U+2010, U+2011, U+2060,
  U+A789 and U+FEFF. `LiberationSans`: nothing removed (the control for the rebuild), without U+200B to U+200F,
  without U+A789, without U+A789 and U+003A, without U+2010,
  without U+002D and U+2010, without U+200B alone, without U+200C to U+200F (U+200B kept). Membership of U+002D is
  recorded too. `BIZUDGothic`: nothing removed, without U+003A.
- U12, a mandatory size: whether the match of a sized descriptor keeps the size, or is nil, when the mandatory set
  holds `kCTFontSizeAttribute` (and the same for a descriptor without a size) is recorded by
  `match_mandatory_family_key`; its golden is the answer.
- U15, a trait or style no face has: D15's best match for a family with weight -0.6 or 0.8 and for an unknown style
  is recorded by `font_from_family_and_weight_trait`.
- U16, a rotating or baseline-slanting matrix (`b` not 0) in the descriptor: ascent, descent and advance are
  recorded by `font_matrix_from_call_and_descriptor`.
- U15, traits without a face or a family: the font for the family `Liberation Sans` with italic and with bold and
  italic is recorded by `font_from_family_and_symbolic_bold`; for a descriptor with only a bold symbolic trait, only
  the weight trait 0.4 or only the style `Bold`, and only the symbolic traits italic, monospace, or bold and
  monospace, by `font_from_empty_descriptor`. Each records whether the font is a
  test font, its name if so, its size and its symbolic traits; the goldens are the answer.
- U5, the languages of a face: `copy_attribute_each_key_named_japanese` reads them for the family
  `Liberation Sans`, for `BIZUDGothic-Regular`, and for renamed copies of `LiberationSans-Regular` whose `cmap` is
  rebuilt, with any point on an existing glyph: ASCII only; every letter and mark of planes 0 to 2 (general category
  L or M of Unicode 15.0); the basic Latin letters, the Russian letters, the Greek letters or the kana only; the
  original set with the `OS/2` Unicode ranges, code page ranges or both cleared, with the Windows name records
  marked Japanese, or without `GSUB` and `GPOS`; and the original set less one point, for 10 points, recording the
  languages dropped and added against the unedited rebuild. A language listed twice stays twice in each record.
  The same probe reads the features of two faces, a named gap, so the languages are not judged apart from them.
- U5, not probed: finding by bisection, for every listed language, the points whose removal drops it. Each step is
  a font written, registered and read, and several hundred languages over sets of thousands of points need more
  steps than one probe's second (R19) holds.

## Not probed

- Variations and features (no test font has axes), downloadable and system fonts, collections, color glyphs.
- The stylistic class of a font beyond what the test faces' `OS/2` tables hold.
- A trait copy to an italic face that exists: needs an italic test font.
