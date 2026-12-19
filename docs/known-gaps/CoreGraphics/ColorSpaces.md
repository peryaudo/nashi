<!-- SPDX-License-Identifier: Apache-2.0 -->
# CoreGraphics/ColorSpaces gaps

2026-12-19 (spec): these members have a documentation page under
https://developer.apple.com/documentation/coregraphics/cgcolorspace and no `api-docs` entry, since the
area does not cover them (`docs/spec/CoreGraphics/ColorSpaces.md`, "Scope"):

- `init(calibratedGrayWhitePoint:blackPoint:gamma:)`,
  `init(calibratedRGBWhitePoint:blackPoint:gamma:matrix:)`, `init(labWhitePoint:blackPoint:range:)`,
  `init(patternBaseSpace:)`, `init(propertyListPlist:)`, `copyPropertyList()` and `typeID`.
- `init(iccBasedNComponents:range:profile:alternate:)`, which takes its profile from a `CGDataProvider`.
- `init(platformColorSpaceRef:)`, deprecated since iOS 15.0 and no longer supported by its page.
- The conformances `Encodable`, `Decodable` and `CVAttachmentValueRepresentable` (CoreVideo).

The generic RGB and generic gray names and `CGColorSpaceGetName` have Objective-C pages only
(https://developer.apple.com/documentation/coregraphics/kcgcolorspacegenericrgb,
https://developer.apple.com/documentation/coregraphics/kcgcolorspacegenericgray,
https://developer.apple.com/documentation/coregraphics/cgcolorspacegetname), so no Swift declaration of them
is specified.
