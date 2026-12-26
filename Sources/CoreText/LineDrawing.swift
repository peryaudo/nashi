// SPDX-License-Identifier: Apache-2.0

// Glyph mapping, glyph paths and text drawing: docs/spec/CoreText/LineDrawing.md.
import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

public let kCTForegroundColorAttributeName: CFString = "CTForegroundColor"
public let kCTForegroundColorFromContextAttributeName: CFString = "CTForegroundColorFromContext"

// CoreGraphics paints glyph outlines, whose state its public members do not show. A run is a fill
// color, a stroke width in points signed as the attribute is, a stroke color and its glyphs.
@_silgen_name("_NashiDrawGlyphRuns")
private func nashiDrawGlyphRuns(_ context: CGContext,
                                _ runs: [(CGColor?, CGFloat, CGColor?,
                                          [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])])

/// What the attributes ask of a UTF-16 unit of a line.
internal struct TextPaint: Equatable {
    let attributes: LineAttributes
    /// What the string holds for the unit, which its glyph run answers.
    let source: RunAttributes

    static func == (lhs: TextPaint, rhs: TextPaint) -> Bool { lhs.attributes == rhs.attributes }
}

/// What the color and stroke attributes ask of a glyph. Glyphs that differ are drawn as separate
/// runs, even in the same color (U37).
internal struct RunPaint: Equatable {
    let color: CGColor?
    let fromContext: Bool?
    let strokeWidth: CGFloat
    let strokeColor: CGColor?
}

internal extension CTFont {
    /// A glyph's contours at the font's size and under its matrix, moved by `transform` after both.
    /// `served` is the face whose glyph it is, when that is not the font's own.
    func outline(_ glyph: UInt32, of served: FontFace? = nil,
                 applying transform: CGAffineTransform) -> [(UInt8, [CGPoint])] {
        let drawn = served ?? face
        let units = size / CGFloat(drawn.units)
        let whole = CGAffineTransform(scaleX: units, y: units).concatenating(matrix).concatenating(transform)
        return drawn.outline(glyph).map { kind, points in (kind, points.map { $0.applying(whole) }) }
    }
}

private extension CGAffineTransform {
    var withoutTranslation: CGAffineTransform { CGAffineTransform(a: a, b: b, c: c, d: d, tx: 0, ty: 0) }
    var isFinite: Bool { [a, b, c, d, tx, ty].allSatisfy { $0.isFinite } }
}

/// The color of a value, which a line that is drawn needs to be one.
internal func drawnColor(_ value: TextColor?, member: String) -> CGColor? {
    switch value {
    case nil: return nil
    case .color(let color): return color
    case .other: nashiUnimplemented(member)
    }
}

extension RunPaint {
    init(_ asked: LineAttributes, member: String) {
        let width = asked.strokeWidth * asked.font.size / 100
        let color = drawnColor(asked.foreground, member: member)
        self.init(color: color, fromContext: asked.fromContext, strokeWidth: width,
                  strokeColor: width == 0 ? nil
                      : drawnColor(asked.strokeColor, member: member) ?? color ?? CGColor(gray: 0, alpha: 1))
    }
}

internal func drawGlyphs(_ runs: [(paint: RunPaint, glyphs: [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])],
                         in context: CGContext) {
    guard !runs.isEmpty else { return }
    nashiDrawGlyphRuns(context, runs.map { run in
        let color = run.paint.fromContext == true ? nil : run.paint.color ?? CGColor(gray: 0, alpha: 1)
        return (color, run.paint.strokeWidth, run.paint.strokeColor, run.glyphs)
    })
}

public func CTLineDraw(_ line: CTLine, _ context: CGContext) {
    let member = "CTLineDraw(_:_:)"
    guard !line.text.isEmpty, let first = line.attributes.first else { return }
    let matrix = context.textMatrix
    // No answer says what is drawn for half a surrogate pair.
    guard matrix.isFinite, !line.cuts else { nashiUnimplemented(member) }
    // What a font without a width or a height draws is not recorded.
    guard line.attributes.allSatisfy({ $0.font.hasMeasurableMatrix }) else { nashiUnimplemented(member) }
    // Drawing a frame line with explicit right-to-left offsets is unrecorded.
    guard line.rightToLeftOffsets == nil else { nashiUnimplemented(member) }
    // Core Graphics is sent to a foreground color that is none, and the process ends.
    precondition(!line.attributes.contains { $0.foreground == .other && $0.hasCoreTextForeground },
                 "CTLineDraw(_:_:): the foreground color is not a CGColor")
    // A truncated or justified line, and one with a tab, draws its runs where they stand.
    if line.composition != nil || line.text.contains("\t") {
        drawRuns(of: line, context, member: member)
        return
    }
    var pen = Pen()
    var placed: [PlacedGlyph] = []
    var hanging: CGFloat = 0
    let visual = line.isBidirectional
        ? line.visualGlyphs(member: member).map { (glyph: $0.glyph, hangs: $0.hangs) }
        : shapeLine(line.text, line.attributes, following: line.followingRun, member: member)
            .map { (glyph: $0, hangs: false) }
    for (glyph, hangs) in visual {
        let start = pen.x
        pen.advance(glyph)
        placed.append(PlacedGlyph(glyph: glyph, start: start, end: pen.x))
        if hangs { hanging += pen.x - start }
    }
    // What hangs before a right-to-left line stands before its origin.
    if hanging != 0 {
        placed = placed.map { PlacedGlyph(glyph: $0.glyph, start: $0.start - hanging, end: $0.end - hanging) }
    }
    drawUnderlines(line, placed, context, member: member)
    var runs: [(paint: RunPaint,glyphs: [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])] = []
    for item in placed {
        let glyph = item.glyph
        guard let face = glyph.face else { continue }
        let asked = line.attributes[glyph.cluster]
        let font = asked.font
        let paint = RunPaint(asked, member: member)
        if runs.last?.paint != paint { runs.append((paint, [])) }
        // A font matrix moves a shaper offset by its b and twice its c (U41).
        let x = (item.start + glyph.offset.x * glyph.scale) * font.matrix.a
            + 2 * font.matrix.c * glyph.offset.y * glyph.scale
        let y = (font.matrix.b + font.matrix.d) * glyph.offset.y * glyph.scale + asked.baselineOffset
        let origin = CGPoint(x: matrix.tx + x, y: matrix.ty + y)
        // The text matrix shapes the glyph; the advances do not pass through it (U15).
        let move = matrix.withoutTranslation.concatenating(CGAffineTransform(translationX: origin.x, y: origin.y))
        runs[runs.count - 1].glyphs.append((origin, font.outline(glyph.glyph, of: face, applying: move)))
    }
    drawGlyphs(runs, in: context)
    // A line of a font with a matrix leaves the position (U26).
    if first.font.hasIdentityMatrix { context.textPosition.x += line.width }
}

private func drawRuns(of line: CTLine, _ context: CGContext, member: String) {
    let matrix = context.textMatrix
    guard line.width.isFinite else { nashiUnimplemented(member) }
    var drawn: [(paint: RunPaint, glyphs: [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])] = []
    for run in line.glyphRuns(member: member) {
        let asked = run.paint.attributes
        // Where such a line puts an underline is not recorded.
        guard asked.underline == 0, run.font.hasIdentityMatrix else { nashiUnimplemented(member) }
        precondition(!(asked.foreground == .other && asked.hasCoreTextForeground),
                     "CTLineDraw(_:_:): the foreground color is not a CGColor")
        let paint = RunPaint(asked, member: member)
        if drawn.last?.paint != paint { drawn.append((paint, [])) }
        for index in 0..<run.count {
            let position = run.positions[index]
            let origin = CGPoint(x: matrix.tx + position.x, y: matrix.ty + position.y)
            let move = matrix.withoutTranslation.concatenating(CGAffineTransform(translationX: origin.x, y: origin.y))
            drawn[drawn.count - 1].glyphs.append(
                (origin, run.font.outline(UInt32(run.glyphs[index]), of: run.faces[index], applying: move)))
        }
    }
    drawGlyphs(drawn, in: context)
    context.textPosition.x += line.width
}

public func CTFrameDraw(_ frame: CTFrame, _ context: CGContext) {
    for (line, origin) in zip(frame.lines, frame.origins) {
        context.textPosition = CGPoint(x: frame.pathOrigin.x + origin.x, y: frame.pathOrigin.y + origin.y)
        CTLineDraw(line, context)
    }
}

public func CTFontDrawGlyphs(
    _ font: CTFont, _ glyphs: UnsafePointer<CGGlyph>, _ positions: UnsafePointer<CGPoint>, _ count: Int,
    _ context: CGContext
) {
    let member = "CTFontDrawGlyphs(_:_:_:_:_:)"
    // Where a vertically oriented font puts its outlines is not established.
    guard !font.options.isVertical else { nashiUnimplemented(member) }
    let matrix = context.textMatrix
    guard count >= 0, matrix.isFinite else { nashiUnimplemented(member) }
    guard count > 0 else { return }
    var drawn: [(origin: CGPoint, commands: [(UInt8, [CGPoint])])] = []
    for index in 0..<count {
        let position = positions[index]
        guard position.x.isFinite, position.y.isFinite else { nashiUnimplemented(member) }
        let move = CGAffineTransform(translationX: position.x, y: position.y).concatenating(matrix)
        drawn.append((position.applying(matrix), font.outline(UInt32(glyphs[index]), applying: move)))
    }
    nashiDrawGlyphRuns(context, [(nil, 0, nil, drawn)])
}

public func CTFontCreatePathForGlyph(
    _ font: CTFont, _ glyph: CGGlyph, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CGPath? {
    let transform = matrix?.pointee ?? .identity
    guard transform.isFinite, !font.options.isVertical else { nashiUnimplemented("CTFontCreatePathForGlyph(_:_:_:)") }
    let commands = font.outline(UInt32(glyph), applying: transform)
    guard !commands.isEmpty else { return nil }
    let path = CGMutablePath()
    for (kind, points) in commands {
        switch kind {
        case 0: path.move(to: points[0])
        case 1: path.addLine(to: points[0])
        case 2: path.addQuadCurve(to: points[1], control: points[0])
        case 3: path.addCurve(to: points[2], control1: points[0], control2: points[1])
        default: path.closeSubpath()
        }
    }
    return path
}
