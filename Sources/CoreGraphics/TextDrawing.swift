// SPDX-License-Identifier: Apache-2.0

// Text state of a context and the painting of glyph outlines: docs/spec/CoreText/LineDrawing.md.
internal import NashiRuntime

extension CGContext {
    public var textPosition: CGPoint {
        get { CGPoint(x: textMatrix.tx, y: textMatrix.ty) }
        set {
            textMatrix.tx = newValue.x
            textMatrix.ty = newValue.y
        }
    }

    public func setTextDrawingMode(_ mode: CGTextDrawingMode) {
        guard (0...7).contains(mode.rawValue) else { nashiUnimplemented("CGContext.setTextDrawingMode(_:)") }
        state.textDrawingMode = mode
    }

    public func setFontSize(_ size: CGFloat) {
        guard size.isFinite, size >= 0 else { nashiUnimplemented("CGContext.setFontSize(_:)") }
        state.fontSize = size
    }
}

// Internal Swift ABI entry points for CoreText.
@_silgen_name("_NashiTextDrawingClips")
@usableFromInline
internal func nashiTextDrawingClips(_ context: CGContext) -> Bool {
    context.state.textDrawingMode.rawValue >= CGTextDrawingMode.fillClip.rawValue
}

// Paints one call's glyph outlines, given in user space, as the text drawing mode says. A run
// with a color sets the fill color, which stays set. The current path is left alone.
@_silgen_name("_NashiDrawGlyphRuns")
@usableFromInline
internal func nashiDrawGlyphRuns(_ context: CGContext, _ runs: [(CGColor?, [(UInt8, [CGPoint])])]) {
    let mode = context.state.textDrawingMode
    let fills = [CGTextDrawingMode.fill, .fillStroke, .fillClip, .fillStrokeClip].contains(mode)
    let strokes = [CGTextDrawingMode.stroke, .fillStroke, .strokeClip, .fillStrokeClip].contains(mode)
    var all = PathCore()
    for (color, commands) in runs {
        if let color { context.setFillColor(color) }
        guard !commands.isEmpty, context.finiteTransform else { continue }
        let path = pathCore(from: commands)
        all.elements += path.elements
        if fills { context.draw(path.applying(context.ctm), rule: .winding, clear: false) }
        if strokes { context.strokeUserPath(path, width: context.state.lineWidth) }
    }
    guard nashiTextDrawingClips(context) else { return }
    // What a clip mode makes of a call without outlines is not observed.
    guard !all.elements.isEmpty else { nashiUnimplemented("CGContext text clipping") }
    let shape = all.applying(context.ctm)
    context.intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding)
}
