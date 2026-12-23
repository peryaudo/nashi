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
// mode says. A run with a color sets the fill color, which stays set. Under a clip mode each run
// intersects the clip by itself, to nothing if it has no outline. The current path is left alone.
@_silgen_name("_NashiDrawGlyphRuns")
@usableFromInline
internal func nashiDrawGlyphRuns(_ context: CGContext,
                                 _ runs: [(CGColor?, [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])]) {
    let mode = context.state.textDrawingMode
    let fills = [CGTextDrawingMode.fill, .fillStroke, .fillClip, .fillStrokeClip].contains(mode)
    let strokes = [CGTextDrawingMode.stroke, .fillStroke, .strokeClip, .fillStrokeClip].contains(mode)
    let clips = [CGTextDrawingMode.fillClip, .strokeClip, .fillStrokeClip, .clip].contains(mode)
    for (color, glyphs) in runs {
        if let color { context.setFillColor(color) }
        guard context.finiteTransform else { continue }
        let commands = glyphs.flatMap { snapped($0, to: context.ctm) }
        let path = pathCore(from: commands)
        let shape = path.applying(context.ctm)
        if fills { context.draw(shape, rule: .winding, clear: false) }
        if strokes && !commands.isEmpty { context.strokeUserPath(path, width: context.state.lineWidth) }
        if clips { context.intersectClip(shape, bounds: shape.finiteContours.controlBounds, rule: .winding) }
    }
}
