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

// Internal Swift ABI entry point for CoreText: paints the glyph outlines of runs, given in user
// space, as the text drawing mode says. A run with a color sets the fill color, which stays set.
// Under a clip mode each run intersects the clip by itself, to nothing if it has no outline. The
// current path is left alone.
@_silgen_name("_NashiDrawGlyphRuns")
@usableFromInline
internal func nashiDrawGlyphRuns(_ context: CGContext, _ runs: [(CGColor?, [(UInt8, [CGPoint])])]) {
    let mode = context.state.textDrawingMode
    let fills = [CGTextDrawingMode.fill, .fillStroke, .fillClip, .fillStrokeClip].contains(mode)
    let strokes = [CGTextDrawingMode.stroke, .fillStroke, .strokeClip, .fillStrokeClip].contains(mode)
    let clips = [CGTextDrawingMode.fillClip, .strokeClip, .fillStrokeClip, .clip].contains(mode)
    for (color, commands) in runs {
        if let color { context.setFillColor(color) }
        guard context.finiteTransform else { continue }
        let path = pathCore(from: commands)
        let shape = path.applying(context.ctm)
        if fills { context.draw(shape, rule: .winding, clear: false) }
        if strokes && !commands.isEmpty { context.strokeUserPath(path, width: context.state.lineWidth) }
        if clips { context.intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding) }
    }
}
