<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIFontDescriptor

Spec memo for `UIFontDescriptor` and its nested types, and for the members of `UIFont` that lead to and from a
descriptor. "Documented behavior" holds own-words summaries of the cited pages. "Recorded elsewhere" cites goldens of
UIKit/UIFontTextStyles. The oracle has not run for this area.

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

## Unspecified: confirm with a probe

Constants. The values form domains that no rule generates, so each is to be recorded whole (R68).
- P1. The raw values of the twelve `AttributeName`, four `TraitKey`, four `FeatureKey` and four `SystemDesign`
  constants. For `FeatureKey`, whether `type` equals `featureIdentifier` and `selector` equals `typeIdentifier`.
- P2. The raw value of each of the twenty `SymbolicTraits` constants.
- P3. Whether `init(rawValue:)` and `FeatureKey.init(_:)` keep an unknown string, and equal the constant of the same
  string.

Making a descriptor
- P4. `init()` and `init(fontAttributes: [:])`: the dictionary, `pointSize`, `postscriptName`, `symbolicTraits`,
  whether the two are equal, and what font `UIFont(descriptor:size: 0)` and with size 20 give (equality with a system
  font, or a test face).
- P5. `init(name:size:)` for a BIZ face: whether `fontAttributes` holds exactly name and size; `postscriptName` and
  `symbolicTraits` (of the face, or 0). The same for the name in other letter case, the family name, the full name and
  an unknown name: whether the string is kept or resolved. Sizes 0 and negative.
- P6. `init(name:matrix:)` with a scaling and with the identity: the keys, `matrix`, `pointSize`, and the
  `pointSize` and metrics of the font made from it at size 0 and 20.
- P7. `init(fontAttributes:)` with family only, family and face, family and symbolic bold, family and a weight trait,
  a name that contradicts the family or the traits, and a key that is no constant: whether `fontAttributes` returns
  the dictionary as given, `pointSize` without a size, `postscriptName` without a name (resolved or empty), and which
  face `UIFont(descriptor:size:)` gives.
- P8. `fixedAdvance`, `featureSettings`, `cascadeList`, `characterSet` and `visibleName`: whether they are read back,
  and whether `fixedAdvance` changes the measured width of a string.

Variants
- P9. `withFamily` and `withFace` on a descriptor of a BIZ face by name, and on one by family: the keys afterwards
  (is `name` dropped), the resolved name, whether bold is kept, "Bold" and "Regular", an unknown family or face, and a
  system descriptor given the test family.
- P10. `withSize`: the keys, `pointSize` at 0 and negative, and that the receiver is unchanged.
- P11. `withSymbolicTraits` on test fonts with the empty set on the bold face (regular, or unchanged), on a family-only
  descriptor, with a trait no BIZ face has (condensed, expanded, vertical, a class) and with monospace: nil, ignored
  or reported. On system fonts, the same for the traits other than bold and italic, only by traits, size, nil and
  equality; tight and loose leading through the font's `leading` and `lineHeight`.
- P12. `withMatrix`: the matrix read back and the font made from it, as P6.
- P13. `addingAttributes`: with nothing (equal to the receiver), a size, a family on a named descriptor, a traits
  dictionary with a weight or symbolic bold: which wins, and whether dictionaries merge or are replaced.
- P14. `withDesign`: nil for a descriptor of a BIZ face and for one by attributes; for a system font by size and
  weight, by `preferredFont` and by `preferredFontDescriptor`, whether each of the four designs is non-nil, keeps
  `pointSize` and `symbolicTraits`, which results equal the receiver or each other, and an unknown design.

Matching
- P15. `matchingFontDescriptors` for the test family with nil, empty and `[.family]` keys: the count, the
  `postscriptName`s and their order, their `pointSize` and keys. With a size in the receiver. With a mandatory key
  the receiver lacks, an unknown family, a name, a face, and symbolic bold.

Queries, equality and copies
- P16. `object(forKey:)` and `fontAttributes` for a key that is absent and for one the font could answer (family and
  face of a name-only descriptor). The `traits` value of a test face: its keys, numbers and types. `matrix` when
  unset.
- P17. Equality and hash: two equal constructions; `init(name:size:)` against `init(fontAttributes:)` with the same
  pairs and against the `fontDescriptor` of the same font; a different size; a name in other case; a family-only
  against a name descriptor that resolve to one face; a descriptor after `addingAttributes([:])`.
- P18. `copy(with:)`: the same object or another equal one. `supportsSecureCoding`: the value.

Fonts
- P19. `fontDescriptor` of a test font: the keys, the values of name and size, and whether
  `UIFont(descriptor:size: 0)` of it equals the font. Of a system font: `pointSize`, `symbolicTraits`, and equality of
  the rebuilt font.
- P20. `UIFont(descriptor:size:)` for a descriptor that names no font (unknown name or family): whether the result is
  a test face, and its `pointSize`. For one without a size at size 0.
- P21. `preferredFontDescriptor(withTextStyle:)` for each of the thirteen styles: `pointSize`, `symbolicTraits`,
  equality with `preferredFont(forTextStyle:).fontDescriptor`, equality of the font made from it with
  `preferredFont`, and of the nil-traits form. An unknown style.
- P22. After registration, whether `familyNames` holds `BIZ UDGothic` once, and whether it did before.
  `fontNames(forFamilyName:)` for it: the names and their order; for it in other case, a PostScript name, an empty and
  an unknown name.

## Not probed

- `preferredFontDescriptor(withTextStyle:compatibleWith:)` with traits: the target declares no initializer of
  `UITraitCollection`. The call for each content size category would settle it.
- Archiving and `init(coder:)`: an archive round trip of a test descriptor would settle it.
- Names, attribute values and metrics of system fonts, including those of the designs: outside what probes may record.
