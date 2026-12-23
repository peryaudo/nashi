<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIFontDescriptor

Spec memo for `UIFontDescriptor` and its nested types, and for the members of `UIFont` that lead to and from a
descriptor. "Documented behavior" holds own-words summaries of the cited pages. "Recorded elsewhere" cites goldens of
UIKit/UIFontTextStyles. "Oracle answers" cites the goldens of this area, in
`conformance/goldens/UIKit/UIFontDescriptor/`, by probe name.

## Sources

Read 2026-12-22, one page a second, in their JSON form under `https://developer.apple.com/tutorials/data/documentation/...`.
`D` stands for `https://developer.apple.com/documentation/uikit/uifontdescriptor`, `F` for
`https://developer.apple.com/documentation/uikit/uifont`.

| Tag | Page |
|---|---|
| [desc] | D |
| [make] | D/init(), D/init(fontattributes:), D/init(name:size:), D/init(name:matrix:), D/init(coder:) |
| [pref] | D/preferredfontdescriptor(withtextstyle:), D/preferredfontdescriptor(withtextstyle:compatiblewith:) |
| [with] | D/addingattributes(_:), D/withfamily(_:), D/withface(_:), D/withsize(_:), D/withmatrix(_:), D/withsymbolictraits(_:) |
| [design] | D/withdesign(_:), D/systemdesign and its member pages |
| [match] | D/matchingfontdescriptors(withmandatorykeys:) |
| [query] | D/fontattributes, D/object(forkey:), D/matrix, D/pointsize, D/postscriptname, D/symbolictraits-swift.property |
| [attr] | D/attributename and its member pages |
| [traitkey] | D/traitkey and its member pages |
| [feature] | D/featurekey and its member pages |
| [traits] | D/symbolictraits-swift.struct and its member pages |
| [class] | D/class |
| [byDesc], [ofFont] | F/init(descriptor:size:), F/fontdescriptor |
| [names] | F/familynames, F/fontnames(forfamilyname:) |

## Scope and ownership

- This area holds `UIFontDescriptor`, `SymbolicTraits`, `Class`, `AttributeName`, `TraitKey`, `FeatureKey` and
  `SystemDesign` whole. The members of `UIFont` named here keep their entries under
  [UIFontTextStyles](UIFontTextStyles.md), which owns `UIFont`.
- The compile probes that existing entries name under UIKit/UIFontTextStyles stay there.
- The fonts a probe may name are the test fonts: BIZ UDGothic regular and bold, registered and checked as "How the
  public probes find the font" in [LineMeasure](../CoreText/LineMeasure.md) says. A system font is described only by
  `symbolicTraits`, `pointSize`, whether a result is nil, and equality (also equality of one value with another, such
  as of `object(forKey: .textStyle)` with the style's raw value). No name of it is recorded. Of the installed families
  only the test family is recorded, never the list.
- At most eighty public probes. The compile probes that the new entries name are ten; they share the rest.

## Documented behavior

Descriptors
- D1. A font descriptor is a collection of attributes that describes a font, all of them optional. It can be used to
  make or modify a `UIFont`, it can describe a font partly (for example by family only) and be matched, and it can be
  archived [desc].
- D2. `init(fontAttributes:)` makes a descriptor of the given attributes; with nil (the default argument is empty) the
  dictionary is empty. `init(name:size:)` sets the name and size attributes, `init(name:matrix:)` the name and matrix
  attributes. `init()` makes a descriptor [make].
- D3. `preferredFontDescriptor(withTextStyle:)` gives a descriptor holding the text style and the content size category
  the user chose; the second form takes the category from a trait collection [pref].
- D4. `addingAttributes(_:)` gives a new descriptor in which the given attributes take precedence over the existing
  ones [with].
- D5. `withFamily(_:)`, `withFace(_:)`, `withSize(_:)`, `withMatrix(_:)` and `withSymbolicTraits(_:)` give a new
  descriptor that is the receiver with that one aspect replaced. Only the result of `withSymbolicTraits` is optional
  [with].
- D6. `withDesign(_:)` changes the design of a descriptor of a system UI font, as those of `systemFont`,
  `preferredFont` and `preferredFontDescriptor`, and gives nil for one that does not describe a system font [design].
- D7. `matchingFontDescriptors(withMandatoryKeys:)` gives the fonts of the system that match the descriptor. The
  values under the mandatory keys must be identical. It is empty when a mandatory key has no value in the receiver or
  no font matches them. Attributes such as the character set do not take part in matching unless mandatory [match].
- D8. `object(forKey:)` gives the attribute under a key, `fontAttributes` the dictionary, `matrix`, `pointSize`,
  `postscriptName` and `symbolicTraits` the corresponding properties [query].

Attributes [attr]
- D9. Value types: `name` (the PostScript name), `family`, `face`, `visibleName` and `textStyle` are strings; `size`
  is a number; `fixedAdvance` a number that replaces the font's glyph advances, 0 by default; `matrix` a
  `CGAffineTransform`, identity by default, applied to the text matrix when rendering, its translation not used;
  `characterSet` a character set, by default the font's; `cascadeList` an array of descriptors, by default the
  system's list for the locale; `traits` a dictionary, by default the font's; `featureSettings` an array of
  dictionaries with a type and a selector.
- D10. In the `traits` dictionary `symbolic` is the symbolic traits as a number. `weight`, `width` and `slant` are
  numbers from -1 to 1 with 0 regular (upright); slant 1 is 30 degrees clockwise. The weights of the faces are about
  -0.8 (ultra-light) to 0.62 (black), `UIFont.Weight` names them, and a weight no face has is served by the closest
  one [traitkey].
- D11. In a feature setting `type` and `selector` are the keys of iOS 15. `featureIdentifier` (a feature type) and
  `typeIdentifier` (despite its name, a selector) are deprecated there [feature].

Traits and designs
- D12. In `SymbolicTraits` the lower 16 bits describe the typeface, the upper 16 its appearance [traits]. `Class` is
  `Int`; its values are the OpenType family classes, held in the upper four bits and read through `classMask`
  [class]. Expanded and condensed exclude each other. For a font of a text style, tight leading takes 2 points from
  the leading and loose leading adds 2. A monospace font may still have more than one advance, as with CJK glyphs
  [traits].
- D13. The designs `default`, `rounded`, `monospaced` and `serif` are the iOS system typefaces SF Pro, SF Pro
  Rounded, SF Mono and New York [design].

Fonts
- D14. `UIFont.init(descriptor:size:)` gives a font matching the descriptor. A size above 0 takes precedence over the
  size attribute [byDesc].
- D15. `fontDescriptor` describes the font with a dictionary of optional attributes [ofFont].
- D16. `familyNames` gives the names of the font families of the system, and `fontNames(forFamilyName:)` the font
  names of one family, each usable with `init(name:size:)` [names].

## Recorded elsewhere

From `conformance/goldens/UIKit/UIFontTextStyles/`; the numbers are those of that memo's answers.

- `named_descriptor_bold`: the bold variant of the descriptor of BIZ UDGothic regular gives a font named
  `BIZUDGothic-Bold`.
- S23, `named_descriptor_*_italic`: the two BIZ faces report traits 1024 (regular) and 1026 (bold), and give nil for
  italic and for bold italic.
- S9, S21, S23: the results of `withSymbolicTraits` with bold, italic and the empty set on system fonts, alone and in
  chains, with the traits the intermediate descriptor reports (bit 14 among them) and those of the font made from it.
- S19: `UIFont(descriptor:size:)` uses a size above 0, positive infinity included; with zero, a negative number,
  negative infinity or NaN the font keeps the descriptor's point size.

## Oracle answers

The numbers P1-P22 are the questions the area asked; the names in parentheses are the public probes.

Contradicted documentation
- D9 says `matrix` is the identity by default. Without the attribute the property is the zero transform
  (`query_absent_and_derived_keys`).
- D7 says a mandatory key without a value in the receiver empties the result. With `.face` mandatory and only a family
  in the receiver both faces match (`matching_unsatisfied`).

Constants (P1-P3)
- P1, P2. The raw values are those of `constant_attribute_names`, `constant_trait_keys_designs`,
  `constant_feature_keys`, `constant_symbolic_typeface` and `constant_symbolic_classes`. `featureIdentifier` equals
  `type` and `typeIdentifier` equals `selector`.
- P3. An unknown string is kept, and a string equal to a constant's makes an equal value (`key_unknown_strings`,
  `key_feature_unlabeled_init`).

Making a descriptor (P4-P8)
- P4. `init()` and an empty dictionary are equal, hold nothing, have `pointSize` 0, a `postscriptName` that is no
  test face's and the traits `classSansSerif`; the font is not a system font, 12 points at size 0
  (`empty_plain_init`, `empty_attribute_dictionary`, `empty_descriptor_font`).
- P5. `init(name:size:)` holds name and size as given, zero and negative too. A name in other letter case, the family
  name and the full name stay in the attributes while `postscriptName` is the face's. An unknown or empty name is its
  own `postscriptName`, with traits 0 (`name_size_*`, `name_other_letter_case`, `name_not_postscript`,
  `name_unknown`).
- P6, P12. `init(name:matrix:)` and `withMatrix` hold the matrix under `NSFontMatrixAttribute` and
  `NSCTFontMatrixAttribute`. The font keeps the point size, its widths scale by `a` and its vertical metrics by `d`
  (`name_matrix_keys`, `name_matrix_font`, `variant_matrix_replaced`).
- P7. The dictionary is returned as given, unknown keys included; without a size `pointSize` is 0 and the font has 12
  points. A family gives its regular face, a face or the symbolic bold trait selects within it, and a weight trait
  picks the closest weight (medium gives bold, light regular). Against a name, a family no face has leaves no font
  (traits 0, another font, the name still the `postscriptName`); traits do not override a name. A typed
  `UIFont.Weight` or `SymbolicTraits` in the traits dictionary is kept in `fontAttributes`
  (`attributes_*`, `font_without_size_attribute`).
- P7, text style. A headline style given by the user, typed or as its raw string, outranks a name: `pointSize` is the
  size attribute or 0, the traits are bold alone, and the font has the size or 12 points and is neither test face
  (`preferred_descriptor_nil_traits_unknown`). Each of the other twelve styles, typed, alone and with a size, does the
  same with its own traits (bold for the two extra large titles, none for the rest), and the font equals the style's
  preferred font at that size (`preferred_descriptor_against_font`).
- P8. All are read back. `fixedAdvance` replaces each glyph's advance. A feature setting and a cascade list keep the
  face, and so do a character set alone and the face's full name as visible name. Another visible name leaves no
  font: the descriptor's traits are 0, and the descriptor of the font made reports `classSansSerif`. A character the
  face lacks takes its width from the listed face, the font differs from the plain one and its descriptor keeps the
  list; a character neither has is as wide as without the list (`attribute_*`).

Variants (P9-P14)
- P9. `withFamily` and `withFace` drop the name; the weight of the dropped name is not kept. A face without a family
  names no test face. An unknown family or face leaves an empty `postscriptName` and traits 0. On a system font
  `withFamily` keeps size and traits and adds bit 14; the font made from that descriptor, or from one given the
  family by `addingAttributes`, is the system font of the receiver
  (`variant_family_*`, `variant_face_*`, `variant_unknown_family_face`).
- P10. `withSize` replaces the size, zero and negative included (`variant_size_values`). A resized system descriptor
  equals one made at that size (`equality_resolved_forms`).
- P11. On a test face bold and italic choose the face and set the name; condensed and expanded give nil; monospace,
  a class and UI-optimized are ignored; vertical is stored as a symbolic trait and not reported. On a system font of
  19 points: condensed and monospace are reported with bit 14, expanded, UI-optimized and a class are not, vertical is
  reported alone. Tight and loose leading change `leading` by -2 and +2 and leave `lineHeight`. The font made with
  expanded, UI-optimized or a class equals the base font. With condensed, monospace or vertical it differs in width,
  with vertical also in `lineHeight` (33.083008 more); size and `leading` stay (`variant_symbolic_*`).
- P13. `addingAttributes` replaces whole values key by key: a traits dictionary replaces the earlier one
  (`adding_*`).
- P14. `withDesign` is nil for a descriptor by name, by family and empty. For a system font every design, an unknown
  one too, gives a descriptor unequal to the receiver and to the others. From each of the thirteen text styles, by
  either source, it reports no traits; from a system font by size and weight, or bold, its traits with bit 14
  (`design_*`). The same holds after bold and italic; a design followed by traits is unequal to the traits
  followed by the design (`design_preferred_descriptor`).

Matching (P15)
- The test family gives the regular and then the bold face, each with the name alone and `pointSize` 0, whatever size
  the receiver holds, mandatory or not. Name, face and symbolic bold narrow it; an unknown family gives nothing
  (`matching_*`).

Queries, equality and copies (P16-P18)
- P16. A descriptor by name answers family, face, traits, name, visible name and character set from its face; matrix
  and text style stay nil. The traits dictionary holds symbolic, weight (0 or 0.4), width 0 and slant 0
  (`query_absent_and_derived_keys`, `query_traits_of_face`).
- P17. Equality is that of the attributes: a family and a name that resolve to one face differ, and so does a name in
  other case. A name descriptor equals the `fontDescriptor` of its font. System font descriptors of one font and size
  are equal however they were made, with equal hashes (`equality_*`).
- P18. `copy(with:)` gives the receiver, and `supportsSecureCoding` is true (`copy_of_descriptor`).

Fonts (P19-P22)
- P19. A test font's descriptor holds name and size; a system font's rebuilds an equal font
  (`font_descriptor_of_test_font`, `font_descriptor_of_system_font`), an italic one made by traits included.
- P20. An unknown name or family gives a font that is neither a test face nor the system font, at the descriptor's
  size (`font_from_unresolved_descriptor`).
- P21. A preferred descriptor has the style's point size, the style's raw value under `textStyle`, and the font's
  traits with bit 14. It is unequal to the font's descriptor and gives an equal font. An unknown style gives
  `pointSize` 0 and `classSansSerif` (`preferred_*`).
- P22. `familyNames` holds the registered family once, still after unregistering. `fontNames(forFamilyName:)` gives
  regular then bold, ignores case, and is empty for a PostScript, empty or unknown name. After unregistering it
  still lists both faces (`names_*`).

## Ended the process

Both are on a descriptor made with `init(fontAttributes:)` of a family and a traits dictionary whose `weight` is a
`UIFont.Weight` itself, not its raw number (bold, the first asked). The simulator threw `NSInvalidArgumentException` for
an unrecognized selector on the boxed Swift value while CoreText matched the traits.

- `UIFont(descriptor:size:)`, class method, size 16.
- `==` against the descriptor with the raw number, instance method `isEqual(_:)` of the typed descriptor, which hashes
  the descriptor and so matches it.

Precondition: a value under a trait key that does not bridge to `NSNumber`; only the bold weight was seen. One step
short, `attributes_family_weight` reads the typed value back from `fontAttributes`; the nearest inputs, the raw numbers,
are in the same probe. A font or a comparison of symbolic traits given as a `SymbolicTraits` value is not asked, for the
same reason.

## Choices of Nashi

Not statements about Apple.

- A descriptor that names no font of the target makes a font of the system font's regular file (T6 of
  [UIFontTextStyles](UIFontTextStyles.md)), which is not a system font: its `fontName` is that file's.
- A preferred descriptor of an unknown style holds only the text style.
- A trait value that is no number ends the process wherever the traits are matched or compared, as under "Ended the
  process".
- A known text style makes the preferred font of that style at the descriptor's size. Its `postscriptName`, derived
  attributes, matching and `withDesign`, and any attribute beside it other than a name and a size, end the process.
- Weights are known only of regular, bold, italic and bold italic faces: choosing or listing among several faces
  of which one is another ends the process. A family with a regular face still gives it when nothing else is asked.
  SwiftUI's bold of an app font does not ask a descriptor: among several bold faces it draws the first by PostScript
  name.
- A system font's `fontName` is `NashiSystemFont-` and its style (T7 of [UIFontTextStyles](UIFontTextStyles.md)).
- A listed descriptor names a face by its name, with or without a size; text that neither the face nor the list has ends the
  process.
- `familyNames` lists, in alphabetical order, the families registered so far; the target has no installed fonts.
- The name of the system font's regular file, used without a registration of that name, names the default font.
- Text with a matrix or a fixed advance is measured by `NSString.size(withAttributes:)`; other measuring and drawing
  with such a font, or with feature settings, ends the process. So does a matrix with rotation, vertical shear or a
  scale that is not positive and finite, and a fixed advance that is negative or not finite.
- The target has no condensed, monospaced or vertical system face: making a font with one of these traits ends the
  process.
- A size attribute that is NaN or not above 0 gives a font of 12 points.
- A query this memo cannot answer ends the process: a face without family or name that some font has, traits or a
  weight without name or family, the attributes of a system font, and trait
  combinations outside P11.

## Not probed

- A face without a family: which font it names depends on the fonts installed on the simulator.
  `variant_face_on_name` records it, and `variant_face_on_family` asks the descriptor's keys and `pointSize` alone.
- A weight trait with `withDesign`, and `withDesign` of a descriptor with a text style among its attributes.
- A family with faces other than the four: weight and width traits, symbolic traits and matching would settle which
  face each takes.
- A user-given text style other than headline as its raw string or beside a name, and any style beside a family or
  traits.
- The line height of text that a cascade list serves, and a listed descriptor at another size than the font.
- A cascade list with a character neither face has: the width itself, which would come from the simulator's installed
  fonts; only its equality with the width without the list is asked.
- Trait combinations on a system font other than those of P11, and leading on a test font.
- `familyNames` before any registration: the probes of a run share a process, and a family once registered stays
  listed after it is unregistered (`names_family_after_registration`), so the answer would depend on which probe ran
  first. The order of families and of italic faces.
- The metrics of a matrix font's `leading` and `xHeight`, and the `fontDescriptor` of a font with a matrix or a fixed
  advance (taken to hold them).
- `preferredFontDescriptor(withTextStyle:compatibleWith:)` with traits: the target declares no initializer of
  `UITraitCollection`. The call for each content size category would settle it.
- Archiving and `init(coder:)`: an archive round trip of a test descriptor would settle it.
- Names, attribute values and metrics of system fonts, including those of the designs: outside what probes may record.
