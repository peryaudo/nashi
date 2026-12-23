<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/TextAttributes

Spec memo for the attributes UIKit adds to attributed strings, as values: the constants of
`NSAttributedString.Key`, `NSUnderlineStyle`, `NSShadow`, `NSTextAttachment` and the attributed
string made from an attachment. What any of them does to measuring, layout or drawing belongs to
later areas. Every statement under "Documented behavior" is an own-words summary of the cited
page; where a golden disagrees, the golden decides.

## Sources

Read 2026-12-23, at most one page per second, in the JSON form under
`https://developer.apple.com/tutorials/data/documentation/...`. The page of each member is the
`url` of its api-docs entry. `D` stands for `https://developer.apple.com/documentation`.

| Tag | Page |
|---|---|
| [K] | D/foundation/nsattributedstring/key and the page of each constant |
| [US] | D/uikit/nsunderlinestyle and the pages of its members; D/uikit/nsunderlinestyle-deprecated-symbols |
| [SH] | D/uikit/nsshadow and the pages of its members; D/appkit/nsshadow/set() |
| [AT] | D/uikit/nstextattachment and the pages of its members; D/appkit/nstextattachment/init(filewrapper:), .../attachmentcell |
| [AC] | D/uikit/nstextattachmentcontainer, D/uikit/nstextattachmentlayout, D/uikit/uiaccessibilitycontentsizecategoryimageadjusting |
| [AS] | D/foundation/nsattributedstring/init(attachment:), .../init(attachment:attributes:) |
| [OB] | D/objectivec/nsobject-swift.class/init() |

## Scope and filing

- `api-docs/UIKit.json`, area `UIKit/TextAttributes`: every constant of [K] except `font` (it
  stays in `UIKit/UIFontTextStyles`), and all of `NSUnderlineStyle`, `NSShadow` and
  `NSTextAttachment`.
- `api-docs/Foundation.json`, area `Foundation/NSAttributedString`, which owns the type:
  `init(attachment:)` and `init(attachment:attributes:)`. Their behavior is specified here and
  their compile probe is `UIKit/TextAttributes/compile_NSAttributedString_attachment`.
  `api-docs/UIKit.json` lists them too, because UIKit declares them.
- The type `NSAttributedString.Key` itself (initializers, `rawValue`, conformances) is specified
  by `docs/spec/Foundation/NSAttributedString.md`.
- Gaps are in `docs/known-gaps/UIKit/TextAttributes.md`.

## Documented behavior

### Keys [K]

Every constant is a `static let` of type `NSAttributedString.Key`. No page states a raw value.
The pages say which object each value is and what an absent attribute means:

| Key | Value | Absent / default |
|---|---|---|
| `font` | `UIFont` | 12-point Helvetica(Neue) |
| `paragraphStyle` | `NSParagraphStyle` | `NSParagraphStyle.default` |
| `foregroundColor`, `backgroundColor` | `UIColor` | black text; no background |
| `strokeColor`, `underlineColor`, `strikethroughColor` | `UIColor` | as the foreground color |
| `underlineStyle`, `strikethroughStyle` | `NSNumber` integer from `NSUnderlineStyle` | none |
| `baselineOffset`, `kern`, `tracking` | `NSNumber` floating point, points | 0 (kern 0 also disables kerning) |
| `strokeWidth` | `NSNumber` floating point, percent of the font size | 0 |
| `ligature` | `NSNumber` integer 0, 1 or 2 | |
| `writingDirection` | `NSArray` of `NSNumber` | |
| `shadow` | `NSShadow` | nil |
| `attachment` | `NSTextAttachment` | nil |
| `link` | `NSURL` (preferred) or `NSString` | nil |
| `textEffect` | `NSString` | nil |
| `textItemTag` | `NSString` | |
| `textHighlightStyle`, `textHighlightColorScheme` | structures of `NSAttributedString` | nil |
| `adaptiveImageGlyph` | `NSAdaptiveImageGlyph` | nil |
| `obliqueness`, `expansion` | `NSNumber` floating point | 0; deprecated in 27.3 |
| `verticalGlyphForm` | `NSNumber` integer; only 0 is defined on iOS | deprecated in 27.3 |

The speech and accessibility-text keys take an `NSString`, `NSNumber` or `NSArray`; the Markdown,
translation, inflection and formatting keys are Foundation's and are only constants here.

Availability: the entries carry each page's versions. `AXSpeechAttributeSSML` (27.0) and
`possessorMorphology` (27.3) are later than the oracle and are not declared. `glyphInfo`,
`superscript`, `cursor`, `markedClauseSegment`, `spellingState`, `textAlternatives`, `toolTip`,
`characterShapeAttributeName`, `usesScreenFontsDocumentAttribute` and most `accessibility...`
keys without "Speech" or "TextCustom/HeadingLevel" name macOS only; they have no iOS
availability and are not declared. The page of `writingToolsExclusionAttributeName` gives the
shorter name `writingToolsExclusion` for macOS only.

### `NSUnderlineStyle` [US]

An `OptionSet` with `Int` raw values: `single`, `thick`, `double`, `patternDot`, `patternDash`,
`patternDashDot`, `patternDashDotDot`, `byWord` (only under or through words). `single` is iOS
6.0, the others 7.0. No page states a raw value. The solid pattern has a constant only in
Objective-C. `init(_: Text.LineStyle)` (iOS 15) converts SwiftUI's line style.

### `NSShadow` [SH]

- An `NSObject` subclass conforming to `NSCopying` and `NSSecureCoding`; iOS 6.0.
- `init()`: offset zero, blur radius 0, the default color.
- `shadowOffset: CGSize`: positive values go right and down.
- `shadowBlurRadius: CGFloat`: default 0; the page says it must not be negative.
- `shadowColor: Any?`: default black with alpha 1/3; nil means no shadow is drawn; the color
  must be convertible to RGBA.
- `set()` names macOS only.

### `NSTextAttachment` [AT]

- An `NSObject` subclass conforming to `NSSecureCoding` (no `NSCopying` is listed), the two
  attachment protocols and `UIAccessibilityContentSizeCategoryImageAdjusting`; iOS 7.0.
- `init(data:ofType:)` is the designated initializer on iOS. With either argument nil the
  attachment has no document contents.
- `init(image:)` (13.0) holds an image; such an attachment adapts to surrounding font and color.
- `init(fileWrapper:)` and `attachmentCell` name macOS only. `NSTextAttachment()` is
  `NSObject`'s initializer [OB].
- `bounds: CGRect`: origin at the glyph position on the baseline; default zero.
- `image: UIImage?`, `contents: Data?`, `fileType: String?`, `fileWrapper: FileWrapper?`.
  Setting `contents` or `fileType` invalidates `image`; on iOS setting `fileWrapper`
  invalidates `image`, `contents` and `fileType`.
- `allowsTextAttachmentView` (15.0) default true; `usesTextAttachmentView` is read-only;
  `lineLayoutPadding` default 0.0.
- `character` is an `Int` class property: the character that stands for an attachment.
- `registerViewProviderClass(_:forFileType:)` and `textAttachmentViewProviderClass(forFileType:)`
  (15.0) keep a class per file type; the latter gives nil when none is registered.
- Layout asks the protocols for bounds and image: a nonzero `bounds` else the image size, and
  `image` else an image from the contents [AC]. That is layout, not this area.

### The attributed string made from an attachment [AS]

`init(attachment:)` gives a string that holds the attachment, with the attachment character as
its base. `init(attachment:attributes:)` (18.0, default `[:]`) also applies the attributes.

## Unspecified: confirm with a probe

The raw values of U1 and U2 are a domain that no rule generates: record it whole, every declared
constant, one line each (R68).

- U1. `rawValue` of every declared key, `font` included. The oracle's compiler may also refuse a
  constant the pages list.
- U2. `rawValue` of each of the eight style constants and of `[]`; which constants `contains`
  which (is `single` contained in `thick` or `double`, `patternDot` in `patternDashDot`); what a
  union such as `[.single, .patternDot, .byWord]` reads.
- U3. `init(rawValue:)` with unknown bits and with -1: kept as given or masked.
- U4. `NSShadow()`: offset, blur, and `shadowColor`: nil or a color, and which `UIColor`
  components (and color space) it has.
- U5. Setters: negative blur (stored, clamped or made absolute), NaN and infinite blur and
  offset, negative offset; `shadowColor = nil` (reads nil or the default); a non-color value
  such as a `String` or a `CGColor` (read back as the same object, converted, or dropped).
  Also a mutable string set and then appended to: whether the same object reads back and with
  which content (`shadow_color_string_value`).
- U6. `copy()`: the receiver or a new object; of the same class for a subclass; whether later
  changes of the original show in the copy.
- U7. Equality and hash of shadows: two `NSShadow()`s; each property differing alone; colors
  that look alike but differ as objects or color spaces; nil against the default color.
  Also the default color set explicitly against a new shadow, a nil color as receiver and
  against a red one in both directions (`shadow_equality_of_defaults`), and two shadows with the
  same NaN blur or NaN offset width (`shadow_nonfinite_values`).
- U8. `NSShadow.supportsSecureCoding` and `NSTextAttachment.supportsSecureCoding`.
- U9. Every property of `NSTextAttachment()`, of `init(data: nil, ofType: nil)`: nil, zero,
  `allowsTextAttachmentView` true, `usesTextAttachmentView` either value.
  `usesTextAttachmentView` also for an image, for PNG data with `public.png` and for a file
  type with a registered provider class, each with `allowsTextAttachmentView` true and false
  (`attachment_view_flag_and_padding`).
- U10. `init(data:ofType:)` with data and a type: whether `contents` and `fileType` read back,
  whether `image` is decoded from PNG data with `public.png` or stays nil, whether
  `fileWrapper` is made; with only one of the two arguments.
- U11. `init(image:)`: `image` is the same instance or not; `bounds` zero or the image's size;
  `contents` and `fileType` nil or derived.
- U12. Side effects, each from a state with all four set: set `image`, `contents`, `fileType`
  (including to the same or a nil value) and read the other three, `image` first after and
  before reading it.
  For attachments from data with a type and from an image: whether two reads of `fileWrapper`
  give one object and what `fileWrapper = nil` leaves (`attachment_with_data_and_type`,
  `attachment_with_image`), and the wrapper's contents and preferred filename
  (`attachment_setting_file_wrapper`).
  On a fresh attachment from data and a type, image never set: `fileType` set to another type
  (`attachment_setting_file_type`) and `image = nil` (`attachment_setting_image`).
- U13. `bounds` with negative size, negative origin, `.null`, NaN: stored as given or
  standardized.
- U14. Equality and hash of attachments made from the same data or image: by identity or by
  content.
- U15. `NSTextAttachment.character` (the number), and whether it is U+FFFC.
- U16. The provider registry: an unregistered type gives nil; after registering a class of the
  probe's own `NSTextAttachmentViewProvider` subclass, if it can be built without TextKit
  objects, or otherwise any `NSObject` subclass, the same class; registering again replaces it.
  Use file types that are unique to each probe.
- U17. `NSAttributedString(attachment:)`: `string` (length and code unit), the attribute keys at
  0, whether the value is the same instance; `NSMutableAttributedString(attachment:)`.
- U18. `init(attachment:attributes:)`: the union of keys; which wins when `attributes` itself
  contains `.attachment`; the empty dictionary.
- U19. How an attributed string holds a shadow or an attachment set with `addAttribute` or
  `init(string:attributes:)`: `attribute(_:at:effectiveRange:)` returns the same instance or a
  copy; after mutating the original, what the string shows (and `copy()`, `mutableCopy()`,
  `attributedSubstring(from:)`).
- U20. Two attributed strings with equal but distinct shadows or attachments: equal or not.
  Adjacent equal shadows: one effective range or two with
  `attribute(_:at:longestEffectiveRange:in:)`.
- U21. `.attachment` added over ordinary characters: kept or removed.
- U22. `.underlineStyle` set to `NSUnderlineStyle.single.rawValue` and to the struct itself:
  what `as? Int`, `as? NSNumber` and `as? NSUnderlineStyle` of the stored value give.

## Oracle answers

Probe names are in `conformance/probes/UIKit/TextAttributes/`.

- U1. The raw values are the ones in `Sources/UIKit/TextAttributes.swift`, one line each:
  `raw_values_rendering_keys`, `raw_values_text_keys`, `raw_values_accessibility_keys`,
  `raw_values_markdown_translation_keys`, `raw_values_deprecated_keys`.
- U2. `[]` 0, `single` 1, `thick` 2, `double` 9, `patternDot` 0x100, `patternDash` 0x200,
  `patternDashDot` 0x300, `patternDashDotDot` 0x400, `byWord` 0x8000. Containment is that of the
  bits, so `double` contains `single`, `thick` does not, and `patternDashDot` contains
  `patternDot` and `patternDash`: `raw_values_NSUnderlineStyle`, `underline_containment_table`,
  `underline_union_members`, `underline_set_operations`, `underline_equality_and_hashing`.
- U3. Unknown bits and -1 are kept: `underline_unknown_bits`.
- U4. Offset zero, blur 0, and a color with extended sRGB components 0, 0, 0, 0.333333:
  `shadow_default_values`.
- U5. Offset and blur are stored as given, also negative, NaN and infinite, though the page says
  the blur must not be negative. A color reads back as the same object, nil reads nil, and a
  string is kept: `shadow_negative_values`, `shadow_nonfinite_values`, `shadow_set_values`,
  `shadow_color_set_to_nil`, `shadow_color_string_value`, `shadow_color_gray_and_extended`.
  The setter sends the value `copyWithZone:` (see "Ended the process") and keeps the result: a
  mutable string appended to after it was set reads back as another object with the old content:
  `shadow_color_string_value`.
- U6. `copy()` is a new object of the receiver's class with the same offset, blur and color
  object; a subclass's own properties are not copied: `shadow_copy_of_shadow`,
  `shadow_copy_of_subclass`.
- U7. Offset, blur and color take part in equality. A new shadow equals one whose color is nil,
  but not one set to black with alpha 1/3 in either color space. The hash follows offset and
  blur and not the color. A new shadow given the default color its getter returned is unequal to
  a new one, and a nil color is unequal to red both ways. Two shadows with the same NaN blur or
  offset width are unequal with equal hashes, and each equals itself:
  `shadow_equality_of_defaults`, `shadow_equality_single_property`,
  `shadow_equality_of_look_alike_colors`, `shadow_nonfinite_values`. Nashi therefore compares the
  color that was set, which a new shadow has none of.
- U8. Both are true: `secure_coding_support`.
- U9. Everything is nil or zero, and both view flags are true. `usesTextAttachmentView` follows
  `allowsTextAttachmentView`, also with an image, PNG data or a registered file type:
  `attachment_default_values`,
  `attachment_nil_data_values`, `attachment_view_flag_and_padding`,
  `attachment_subclass_initializers`.
- U10. Data and type read back as given. `image` stays nil, also for PNG data with `public.png`.
  There is a file wrapper only when both are present: `attachment_with_data_and_type`,
  `attachment_with_data_only`, `attachment_with_type_only`, `attachment_with_unreadable_data`.
- U11. `image` is the same instance, `bounds` zero, `contents` and `fileType` nil, and there is a
  file wrapper: `attachment_with_image`.
- U12. Setting a non-nil `image` clears `contents` and `fileType`. `image = nil` on a fresh
  attachment from data and a type keeps both, and the file wrapper. Setting `contents` or
  `fileType`, also to the same value or nil, clears `image`; setting `contents` keeps a
  `fileType`, and setting `fileType` keeps `contents`. Setting a file wrapper of a `note.txt`
  file clears `image` and `contents` and gives the type `public.plain-text`:
  `attachment_setting_image`, `attachment_setting_contents`, `attachment_setting_same_contents`,
  `attachment_setting_file_type`, `attachment_setting_same_file_type`,
  `attachment_contents_with_image_unread`, `attachment_setting_file_wrapper`.
  Each read of a file wrapper made from data or an image gives a new object, and
  `fileWrapper = nil` then leaves image, contents, type and wrapper as they were, though the page
  says setting the property invalidates the others: `attachment_with_data_and_type`,
  `attachment_with_image`. The wrapper is a regular file named `Attachment.png` with the data's
  bytes, or with a PNG encoding of the image: `attachment_setting_file_wrapper`.
- U13. `bounds` is stored as given: `attachment_bounds_negative_values`,
  `attachment_bounds_null_and_nan`.
- U14. By identity: `attachment_equality_and_hashing`.
- U15. 0xFFFC: `attachment_character_value`.
- U16. An unregistered type, the empty string too, gives nil; the last registration wins:
  `view_provider_unregistered_type`, `view_provider_registration`.
- U17, U18. One U+FFFC with `.attachment` holding the same instance, plus the given attributes;
  the `attachment` argument wins over `.attachment` in the dictionary:
  `attachment_string_contents`, `attachment_string_mutable`, `attachment_string_with_attributes`,
  `attachment_string_with_competing_attachment`, `attachment_string_with_empty_attributes`.
- U19. The string, its copies and substrings hold the same instance and show later changes:
  `string_holds_shadow_instance`, `string_holds_attachment_instance`,
  `string_shows_later_shadow_changes`.
- U20. Strings compare attribute values with their equality. Adjacent equal shadows make one
  effective range that holds the first: `string_equality_with_equal_shadows`,
  `string_equality_with_attachments`, `adjacent_equal_shadow_ranges`.
- U21. It is kept: `attachment_attribute_over_ordinary_text`.
- U22. The stored value keeps its type: a number casts to `Int` and `NSNumber` and not to the
  struct, the struct only to the struct: `underline_style_stored_number`,
  `underline_style_stored_struct`.
- `suggestionHighlight` has a page (iOS 16.0, listed under Foundation), but the oracle's compiler
  reports that `NSAttributedString.Key` has no such member in a file importing Foundation, UIKit
  and CoreGraphics. It has no api-docs entry and is not to be declared.

## Ended the process

- Setting `NSShadow.shadowColor` of a new shadow to a `CGColor` (sRGB, opaque orange) raised an
  `NSInvalidArgumentException`: the setter sends the value `copyWithZone:`, which the `CGColor`
  does not recognize. Precondition: a non-nil value that does not respond to `copyWithZone:`.
  `shadow_color_core_graphics_value` gives the same color wrapped in a `UIColor`, and
  `shadow_color_string_value` a value that is no color but can be copied.

## Compile probes

The api-docs entries name these, in `conformance/probes/UIKit/TextAttributes/`:
`compile_Key_{rendering,text,attachment,accessibility,markdown,translation,formatting,writingTools,other}`
(`other` has no current entry and needs no probe), `compile_NSUnderlineStyle`,
`compile_NSUnderlineStyle_conformances`, `compile_NSUnderlineStyle_init_LineStyle`,
`compile_NSShadow`, `compile_NSShadow_conformances`, `compile_NSTextAttachment`,
`compile_NSTextAttachment_conformances`, `compile_NSTextAttachment_TextKit_conformances`,
`compile_NSTextAttachment_viewProviderClass`, `compile_NSAttributedString_attachment`.
`compile_NSUnderlineStyle_init_LineStyle` needs `import SwiftUI`, and the TextKit one the
protocols; neither is declared in Nashi (known gaps), so they are kept apart from the rest.

## Not probed

Archiving (`encode(with:)`, `init(coder:)`), `description`, the protocols' layout methods,
macOS-only and later-than-oracle members, and everything an attribute does to measuring or
drawing. Also the following, with what Nashi does and the input that would settle it.

- `fileWrapper = nil` after a non-nil wrapper was set, which Nashi cannot do yet: set one, then
  nil, and read image, contents, type and wrapper.

## Declarations

`Sources/UIKit/TextAttributes.swift` (`font` stays in `UIFont.swift`). Archiving, and setting a
non-nil `fileWrapper`, are `nashiUnimplemented`. `NSTextAttachment` declares `init()` as an
override, because declaring the designated initializer would otherwise remove `NSObject`'s.
`init(image:)` is a convenience initializer, so that subclasses inherit it. All keys are
declared in UIKit, also those of Foundation.
