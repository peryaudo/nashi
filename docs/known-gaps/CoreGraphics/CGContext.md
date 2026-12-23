<!-- SPDX-License-Identifier: Apache-2.0 -->
# Known gaps: CoreGraphics/CGContext

- 2026-12-19 (spec): the types below appear in the declarations of `CGContext`'s members and have no
  entry in `api-docs/CoreGraphics.json` yet. A member that names one cannot be declared on the target
  before its type is. No line of `BACKLOG.md` names these:
  - `CGLayer` (https://developer.apple.com/documentation/coregraphics/cglayer);
  - `CGFont`, `CGTextEncoding`, of the text members (`CGGlyph` and `CGTextDrawingMode` have entries since
    2026-12-22, `docs/spec/CoreText/LineDrawing.md`);
  - `CGPDFPage` and `CGDataConsumer`, of the PDF members;
  - `CGToneMapping`, `CGContentToneMappingInfo` and `CGComponent`, of the HDR members;
  - `CGPDFStructureElement`, `CGPDFTagType` and `CGPDFMarkedContentItem`, of the members new in iOS 27.0.
- 2026-12-19 (spec): no area specifies or probes the behavior of the members listed as "none" in the
  ownership table of `docs/spec/CoreGraphics/CGContext.md`. Their entries and compile probes cover the
  declaration only.
- 2026-12-19 (spec): no compile probe can be recorded for the six members introduced in iOS 27.0, later
  than the pinned simulator, nor for the six text members deprecated in iOS 7.0, which the Swift
  importer makes unavailable (the memo, "Entries without a compile probe").

- 2026-12-22 (spec): `CGLayer`, `CGDataConsumer`, `CGToneMapping`, `CGContentToneMappingInfo` and
  `CGComponent` now have entries under `CoreGraphics/LayersAndConsumers` and declarations. The table
  below is as measured before that; no probe was run for this note.

## Probes left failing on the target

`make conform FILTER=CoreGraphics/CGContext` passes 78 of 82. Each of the other 4 has a golden that
records `compiles: true`; the target gives a build error, "cannot find type" for the type named here,
and the member is not declared. Each waits for that type to be declared by the area that owns it; none
has an API entry yet.

| Probe (`compile_CGContext_…`) | Waits for |
|---|---|
| `drawPDFPage` | `CGPDFPage` |
| `setFont` | `CGFont` |
| `setTextDrawingMode` | `CGTextDrawingMode` |
| `showGlyphs_at` | the member itself: `CGGlyph` is declared since `CoreText/FontMetrics` |

- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ContextInventory.swift`:42: CGContext.typeID, CGImage.typeID and CGDataProvider.typeID: whether each equals CFGetTypeID of an instance of its type and differs from the other types' numbers.
- Review finding open, not verified against the oracle: `Sources/CoreGraphics/ContextInventory.swift`:21: CGContext(data:width:height:bitsPerComponent:bytesPerRow:space:bitmapInfo:) with a CGBitmapInfo and a non-nil color space: whether it accepts, rejects and lays out formats as the UInt32 initializer does.
- Review finding open, not verified against the oracle: `docs/spec/CoreGraphics/CGContext.md`:155: CGContext.colorSpace of an 8-bit alpha-only bitmap context created with a nil color space is not recorded.
