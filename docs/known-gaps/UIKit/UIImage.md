<!-- SPDX-License-Identifier: Apache-2.0 -->
# UIKit/UIImage

`UIKit/UIImage` covers images made at run time from a `CGImage` or from PNG and JPEG data. The
members and conformances below are named on
https://developer.apple.com/documentation/uikit/uiimage (read 2026-12-19) and have no `api-docs` entry
and no probe. The class entry therefore has `membersTranscribed: false`.

- Asset catalogs: `init(named:)`, `init(named:in:compatibleWith:)`, `init(named:in:with:)`,
  `init(imageLiteralResourceName:)`, `init(resource:)`, `imageAsset`. They need a compiled catalog in the
  app bundle.
- System symbols: `init(systemName:)`, `init(systemName:compatibleWith:)`,
  `init(systemName:withConfiguration:)`, `init(systemName:variableValue:configuration:)`,
  `init(named:in:variableValue:configuration:)`, `applyingSymbolConfiguration(_:)`,
  `symbolConfiguration`, `UIImage.SymbolConfiguration`, and the standard images `add`, `remove`,
  `actions`, `checkmark` and `strokedCheckmark`. The glyphs are Apple's assets and cannot be in the
  repository (PROMPT.md §2.1 item 8).
- Configurations and traits: `configuration`, `withConfiguration(_:)`, `UIImage.Configuration`,
  `traitCollection`.
- Files: `init(contentsOfFile:)`.
- Core Image: `init(ciImage:)`, `init(ciImage:scale:orientation:)`, `ciImage`.
- Animations: `animatedImage(with:duration:)`, `animatedImageNamed(_:duration:)`,
  `animatedResizableImageNamed(_:capInsets:duration:)`,
  `animatedResizableImageNamed(_:capInsets:resizingMode:duration:)`.
- Preparation and thumbnails: `preparingForDisplay()`, `prepareForDisplay(completionHandler:)`,
  `preparingThumbnail(of:)`, `prepareThumbnail(of:completionHandler:)`, `UIImageReader`.
- Right-to-left layout: `imageFlippedForRightToLeftLayoutDirection()`.
- Baseline: `withBaselineOffset(fromBottom:)`, `imageWithoutBaseline()`.
- Dynamic range: `imageRestrictedToStandardDynamicRange()`, `UIImage.DynamicRange`, and `heicData()`, whose
  codec falls under PROMPT.md §2.3a.
- Deprecated: `stretchableImage(withLeftCapWidth:topCapHeight:)`, `leftCapWidth`, `topCapHeight`.
- Second spellings listed under "Initializers": `init(CGImage:)`, `init(CGImage:scale:orientation:)`,
  `init(CIImage:)`, `init(CIImage:scale:orientation:)` (two pages each),
  `init(named:inBundle:compatibleWithTraitCollection:)`, `init(named:inBundle:withConfiguration:)`.
- Archives and item providers: `init(coder:)` and the conformances `NSCoding`, `NSSecureCoding`,
  `NSItemProviderReading`, `NSItemProviderWriting`, `UIItemProviderPresentationSizeProviding`.
- Other conformances: `UIAccessibilityIdentification`, `AttachableAsImage`, `JournalingSuggestionAsset`,
  `SendableMetatype`, `Copyable`, `Escapable`.

`UIEdgeInsets` (https://developer.apple.com/documentation/uikit/uiedgeinsets), the type of `capInsets` and
`alignmentRectInsets`, has no entries in any area yet. The target item of this area needs an area that
owns it.
