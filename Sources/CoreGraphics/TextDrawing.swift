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

// A glyph's outline and origin, both in user space.
private typealias GlyphOutline = (origin: CGPoint, commands: [(UInt8, [CGPoint])])

// The outline moved so that its origin lies on the whole device pixel at or below it (CoreText
// /LineDrawing U42). The allowance keeps the rounding error of a CTM from costing a pixel.
private func snapped(_ glyph: GlyphOutline, to ctm: CGAffineTransform) -> [(UInt8, [CGPoint])] {
    guard ctm.a * ctm.d - ctm.b * ctm.c != 0 else { return glyph.commands }
    let device = glyph.origin.applying(ctm)
    let pixel = CGPoint(x: (device.x + 1 / 65536).rounded(.down), y: (device.y + 1 / 65536).rounded(.down))
    let target = pixel.applying(ctm.inverted())
    let dx = target.x - glyph.origin.x, dy = target.y - glyph.origin.y
    return glyph.commands.map { kind, points in (kind, points.map { CGPoint(x: $0.x + dx, y: $0.y + dy) }) }
}

// Internal Swift ABI entry point for CoreText: paints the glyphs of runs as the text drawing
// mode says. A run with a fill color sets the context's, which stays set. A run with a stroke
// width is stroked with its stroke color whatever the mode, and filled first where the width is
// negative; the context's stroke state is as before. Under a clip mode each run intersects the
// clip by itself, to nothing if it has no outline. The current path is left alone.
@_silgen_name("_NashiDrawGlyphRuns")
@usableFromInline
internal func nashiDrawGlyphRuns(_ context: CGContext,
                                 _ runs: [(CGColor?, CGFloat, CGColor?,
                                           [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])]) {
    let mode = context.state.textDrawingMode
    let modeFills = [CGTextDrawingMode.fill, .fillStroke, .fillClip, .fillStrokeClip].contains(mode)
    let modeStrokes = [CGTextDrawingMode.stroke, .fillStroke, .strokeClip, .fillStrokeClip].contains(mode)
    let clips = [CGTextDrawingMode.fillClip, .strokeClip, .fillStrokeClip, .clip].contains(mode)
    for (color, strokeWidth, strokeColor, glyphs) in runs {
        let fills = strokeWidth == 0 ? modeFills : strokeWidth < 0
        if let color, strokeWidth <= 0 { context.setFillColor(color) }
        guard context.finiteTransform else { continue }
        let commands = glyphs.flatMap { snapped($0, to: context.ctm) }
        let path = pathCore(from: commands)
        let shape = path.applying(context.ctm)
        if fills { context.draw(shape, rule: .winding, clear: false) }
        if strokeWidth != 0 {
            guard !clips else { nashiUnimplemented("CTLineDraw(_:_:)") }
            context.saveGState()
            if let strokeColor { context.setStrokeColor(strokeColor) }
            if !commands.isEmpty { context.strokeUserPath(path, width: abs(strokeWidth)) }
            context.restoreGState()
        } else {
            if modeStrokes && !commands.isEmpty { context.strokeUserPath(path, width: context.state.lineWidth) }
            if clips { context.intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding) }
        }
    }
}

// Internal Swift ABI entry point for CoreText: fills the rectangles of underlines, which move
// with the device pixel their origin is snapped to, as glyphs do. A nil color is the context's
// stroke color. The graphics state is as before.
@_silgen_name("_NashiFillUnderlines")
@usableFromInline
internal func nashiFillUnderlines(_ context: CGContext,
                                  _ runs: [(CGColor?, (origin: CGPoint, commands: [(UInt8, [CGPoint])]))]) {
    guard context.finiteTransform else { return }
    for (color, underline) in runs {
        context.saveGState()
        if let color { context.setFillColor(color) } else { context.state.fill = context.state.stroke }
        context.draw(pathCore(from: snapped(underline, to: context.ctm)).applying(context.ctm),
                     rule: .winding, clear: false)
        context.restoreGState()
    }
}
