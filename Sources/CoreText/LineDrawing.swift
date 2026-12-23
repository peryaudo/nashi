// SPDX-License-Identifier: Apache-2.0

// Glyph mapping, glyph paths and text drawing: docs/spec/CoreText/LineDrawing.md.
import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

public typealias UniChar = UInt16

public let kCTForegroundColorAttributeName: CFString = "CTForegroundColor"
public let kCTForegroundColorFromContextAttributeName: CFString = "CTForegroundColorFromContext"

// CoreGraphics paints glyph outlines, whose state its public members do not show.
@_silgen_name("_NashiDrawGlyphRuns")
private func nashiDrawGlyphRuns(_ context: CGContext,
                                _ runs: [(CGColor?, [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])])

/// The color attributes of a UTF-16 unit of a line. Units that differ in either are drawn as
/// separate runs, even in the same color (U37).
internal struct TextPaint: Equatable {
    let color: CGColor?
    let fromContext: Bool?
}

private extension CTFont {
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

public func CTLineDraw(_ line: CTLine, _ context: CGContext) {
    let member = "CTLineDraw(_:_:)"
    guard let font = line.font, !line.text.isEmpty else { return }
    let matrix = context.textMatrix
    guard matrix.isFinite else { nashiUnimplemented(member) }
    // The paint of every UTF-16 unit of the text without its line separators, as glyph clusters
    // count them. A character that shaping removes takes the paint of the one behind it, whose
    // cluster starts at it.
    var visible = ""
    var paints: [TextPaint] = []
    var unit = 0
    var removed = 0
    for character in line.text {
        let length = character.utf16.count
        if !character.isLineSeparator {
            visible.append(character)
            if character.isRemovedByShaping {
                removed += length
            } else {
                for place in paints.indices.suffix(removed) { paints[place] = line.paints[unit] }
                removed = 0
            }
            paints += line.paints[unit..<unit + length]
        }
        unit += length
    }
    guard let faces = font.runs(visible) else { nashiUnimplemented(member) }
    // What follows is context for the last face's run only, as `measure` has it.
    let next = font.runs(line.following)?.first
    var runs: [(paint: TextPaint, glyphs: [(origin: CGPoint, commands: [(UInt8, [CGPoint])])])] = []
    var pen: CGFloat = 0
    var start = 0
    for (number, served) in faces.enumerated() {
        let joins = number == faces.count - 1 && next?.face.postScript == served.face.postScript
        let units = font.size / CGFloat(served.face.units)
        for glyph in served.face.shape(served.text, following: joins ? next?.text ?? "" : "", member: member) {
            let paint = paints[start + glyph.cluster]
            if runs.last?.paint != paint { runs.append((paint, [])) }
            // A font matrix moves a shaper offset by its b and twice its c (U41).
            let x = (pen + glyph.offset.x * units) * font.matrix.a + 2 * font.matrix.c * glyph.offset.y * units
            let y = (font.matrix.b + font.matrix.d) * glyph.offset.y * units
            let origin = CGPoint(x: matrix.tx + x, y: matrix.ty + y)
            // The text matrix shapes the glyph; the advances do not pass through it (U15).
            let move = matrix.withoutTranslation.concatenating(CGAffineTransform(translationX: origin.x, y: origin.y))
            runs[runs.count - 1].glyphs.append((origin, font.outline(glyph.glyph, of: served.face, applying: move)))
            pen += glyph.advance * units
        }
        start += served.text.utf16.count
    }
    if !runs.isEmpty {
        nashiDrawGlyphRuns(context, runs.map { run in
            let color = run.paint.fromContext == true ? nil : run.paint.color ?? CGColor(gray: 0, alpha: 1)
            return (color, run.glyphs)
        })
    }
    // A line of a font with a matrix leaves the position (U26).
    if font.hasIdentityMatrix { context.textPosition.x += line.width }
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
    nashiDrawGlyphRuns(context, [(nil, drawn)])
}

public func CTFontCreatePathForGlyph(
    _ font: CTFont, _ glyph: CGGlyph, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CGPath? {
    let transform = matrix?.pointee ?? .identity
    guard transform.isFinite else { nashiUnimplemented("CTFontCreatePathForGlyph(_:_:_:)") }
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

public func CTFontGetGlyphsForCharacters(
    _ font: CTFont, _ characters: UnsafePointer<UniChar>, _ glyphs: UnsafeMutablePointer<CGGlyph>, _ count: CFIndex
) -> Bool {
    guard count >= 0 else { nashiUnimplemented("CTFontGetGlyphsForCharacters(_:_:_:_:)") }
    var all = true
    var index = 0
    while index < count {
        var scalar = UInt32(characters[index])
        var units = 1
        // A surrogate pair's glyph is at its first unit, and 0 at its second (U7).
        if UTF16.isLeadSurrogate(characters[index]), index + 1 < count, UTF16.isTrailSurrogate(characters[index + 1]) {
            scalar = 0x10000 + (scalar - 0xD800) << 10 + UInt32(characters[index + 1]) - 0xDC00
            units = 2
        }
        let glyph = font.face.nominalGlyph(scalar)
        if glyph == 0 { all = false }
        glyphs[index] = CGGlyph(glyph)
        if units == 2 { glyphs[index + 1] = 0 }
        index += units
    }
    return all
}
