<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGContext

- 2026-12-19 (spec): the types below appear in the declarations of `CGContext`'s members and have no
  entry in `api-docs/CoreGraphics.json` yet. A member that names one cannot be declared on the target
  before its type is. `CGImage`, `CGPattern`, `CGShading` and `CGInterpolationQuality` fall within
  M6's baselines `CoreGraphics/CGImage`, `Patterns`, `Shading` and `ImageDrawing`. No line of
  `BACKLOG.md` names these:
  - `CGLayer` (https://developer.apple.com/documentation/coregraphics/cglayer);
  - `CGFont`, `CGGlyph`, `CGTextDrawingMode`, `CGTextEncoding`, of the text members;
  - `CGPDFPage` and `CGDataConsumer`, of the PDF members;
  - `CGToneMapping`, `CGContentToneMappingInfo` and `CGComponent`, of the HDR members;
  - `CGPDFStructureElement`, `CGPDFTagType` and `CGPDFMarkedContentItem`, of the members new in iOS 27.0.
- 2026-12-19 (spec): no area specifies or probes the behavior of the members listed as "none" in the
  ownership table of `docs/spec/CoreGraphics/CGContext.md`. Their entries and compile probes cover the
  declaration only.
- 2026-12-19 (spec): no compile probe can be recorded for the six members introduced in iOS 27.0, later
  than the pinned simulator, nor for the six text members deprecated in iOS 7.0, which the Swift
  importer makes unavailable (the memo, "Entries without a compile probe").
