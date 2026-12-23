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
- U6. `copy()`: the receiver or a new object; of the same class for a subclass; whether later
  changes of the original show in the copy.
- U7. Equality and hash of shadows: two `NSShadow()`s; each property differing alone; colors
  that look alike but differ as objects or color spaces; nil against the default color.
- U8. `NSShadow.supportsSecureCoding` and `NSTextAttachment.supportsSecureCoding`.
- U9. Every property of `NSTextAttachment()`, of `init(data: nil, ofType: nil)`: nil, zero,
  `allowsTextAttachmentView` true, `usesTextAttachmentView` either value.
- U10. `init(data:ofType:)` with data and a type: whether `contents` and `fileType` read back,
  whether `image` is decoded from PNG data with `public.png` or stays nil, whether
  `fileWrapper` is made; with only one of the two arguments.
- U11. `init(image:)`: `image` is the same instance or not; `bounds` zero or the image's size;
  `contents` and `fileType` nil or derived.
- U12. Side effects, each from a state with all four set: set `image`, `contents`, `fileType`
  (including to the same or a nil value) and read the other three, `image` first after and
  before reading it.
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
drawing.

## Declarations

`Sources/UIKit/TextAttributes.swift` (`font` stays in `UIFont.swift`). Every body is
`nashiUnimplemented`. `NSTextAttachment` declares `init()` as an override, because declaring the
designated initializer would otherwise remove `NSObject`'s. `init(image:)` is a convenience
initializer, so that subclasses inherit it. All keys are declared in UIKit, also those of
Foundation.
