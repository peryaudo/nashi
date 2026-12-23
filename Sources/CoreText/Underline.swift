// SPDX-License-Identifier: Apache-2.0

// Underlines: docs/spec/CoreText/StringAttributes.md, "Underline".
import CoreGraphics
import Foundation
internal import NashiRuntime

@_silgen_name("_NashiFillUnderlines")
private func nashiFillUnderlines(_ context: CGContext,
                                 _ runs: [(CGColor?, (origin: CGPoint, commands: [(UInt8, [CGPoint])]))])

/// A glyph of a line and the pen before and behind it.
internal struct PlacedGlyph {
    let glyph: LineGlyph
    let start: CGFloat
    let end: CGFloat
}

/// A line of an underline: how far below the baseline it begins and ends.
private struct UnderlineBand {
    let top: CGFloat
    let bottom: CGFloat
    /// The points the line is counted as, which it keeps clear of glyphs on either side.
    let margin: CGFloat
}

private struct UnderlineShape {
    let bands: [UnderlineBand]
    /// Lengths on and off in turn, counted from x zero.
    let dashes: [CGFloat]?
    /// Whether the style is `single`, with or without a pattern.
    let isSingle: Bool

    /// `thickness` is the font's, and `position` how far below the baseline it puts an underline.
    /// `offset` is the baseline offset of the text and `descent` what the line then has below its
    /// baseline. Nil where the style draws nothing.
    init?(style: Int32, thickness: CGFloat, position: CGFloat, offset: CGFloat, descent: CGFloat,
          member: String) {
        let lines = style & 7
        let double = style & 8 != 0
        let pattern = style & 0x700
        // The one other bit observed, 0x20, changes nothing.
        guard style & ~0x72F == 0 else { nashiUnimplemented(member) }
        guard lines != 0 else {
            guard !double else { nashiUnimplemented(member) }
            return nil
        }
        guard lines <= 5, !double || lines <= 2 else { nashiUnimplemented(member) }
        isSingle = lines == 1 && !double
        let whole = thickness.rounded(.up)
        let unit: CGFloat
        if isSingle {
            // A stroke of the font's thickness, one and a half thicknesses below the baseline or
            // as much lower as ends at the font's position. A raised text takes it up, but not
            // above the descent left to the line, nor above the baseline.
            let center = max(1.5 * whole, position.rounded(.down) - whole / 2)
            let moved = max(center - offset, min(descent.rounded(.down) - whole / 2, center - 2), 0)
            bands = [UnderlineBand(top: moved - thickness / 2, bottom: moved + thickness / 2, margin: whole)]
            unit = whole
        } else {
            guard offset <= 0 else { nashiUnimplemented(member) }
            let width = double ? (0.75 * CGFloat(lines) * thickness).rounded()
                : lines == 2 ? 2 * thickness : (CGFloat(lines) * thickness).rounded(.down)
            let margin = width.rounded(.up)
            let height = double ? 3 * width : margin
            let top = max(whole, position.rounded(.down) - height) - offset
            let tops = double ? [top, top + 2 * width] : [top]
            bands = tops.map { UnderlineBand(top: $0, bottom: $0 + width, margin: margin) }
            unit = double ? width : margin / CGFloat(lines)
        }
        let measures: [CGFloat]
        switch pattern {
        case 0:
            dashes = nil
            return
        case 0x100: measures = [3, 3]
        case 0x200: measures = [10, 5]
        case 0x300: measures = [10, 3, 3, 3]
        case 0x400: measures = [10, 3, 3, 3, 3, 3]
        default: nashiUnimplemented(member)
        }
        guard lines <= 2 else { nashiUnimplemented(member) }
        dashes = measures.map { $0 * unit }
    }

    /// The stretches of `from..<to` that are painted.
    func painted(from: CGFloat, to: CGFloat, member: String) -> [(CGFloat, CGFloat)] {
        guard let dashes else { return [(from, to)] }
        let period = dashes.reduce(0, +)
        // A bound on the work of a line of any width.
        guard period > 0, (to - from) / period < 100_000 else { nashiUnimplemented(member) }
        var found: [(CGFloat, CGFloat)] = []
        var start = (from / period).rounded(.down) * period
        while start < to {
            for (index, length) in dashes.enumerated() {
                // A dash covers every point it enters.
                let first = max(start.rounded(.down), from), last = min((start + length).rounded(.up), to)
                if index % 2 == 0, last > first {
                    found.append((first, last))
                }
                start += length
            }
        }
        return found
    }
}

/// The stretch of x that a glyph's outline covers between the heights `low` and `high`.
private func ink(_ commands: [(UInt8, [CGPoint])], low: CGFloat, high: CGFloat) -> (CGFloat, CGFloat)? {
    var found: (CGFloat, CGFloat)?
    var start = CGPoint.zero
    var current = CGPoint.zero
    func line(to end: CGPoint) {
        defer { current = end }
        let rise = end.y - current.y
        var from: CGFloat = 0
        var to: CGFloat = 1
        if rise == 0 {
            guard current.y >= low, current.y <= high else { return }
        } else {
            let first = (low - current.y) / rise, second = (high - current.y) / rise
            from = max(from, min(first, second))
            to = min(to, max(first, second))
            guard from <= to else { return }
        }
        for part in [from, to] {
            let x = current.x + (end.x - current.x) * part
            found = found.map { (min($0.0, x), max($0.1, x)) } ?? (x, x)
        }
    }
    // Curves as sixteen chords, far within a pixel of them at sizes text is drawn at.
    func curve(_ point: (CGFloat) -> CGPoint) {
        for step in 1...16 { line(to: point(CGFloat(step) / 16)) }
    }
    for (kind, points) in commands {
        switch kind {
        case 0:
            start = points[0]
            current = start
        case 1: line(to: points[0])
        case 2:
            let from = current
            curve { t in
                let s = 1 - t
                return CGPoint(x: s * s * from.x + 2 * s * t * points[0].x + t * t * points[1].x,
                               y: s * s * from.y + 2 * s * t * points[0].y + t * t * points[1].y)
            }
        case 3:
            let from = current
            curve { t in
                let s = 1 - t
                let a = s * s * s, b = 3 * s * s * t, c = 3 * s * t * t, d = t * t * t
                return CGPoint(x: a * from.x + b * points[0].x + c * points[1].x + d * points[2].x,
                               y: a * from.y + b * points[0].y + c * points[1].y + d * points[2].y)
            }
        default: line(to: start)
        }
    }
    return found
}

/// Where the white space at the end of the text begins, in UTF-16 units; separators do not count.
private func trailingStart(_ text: String) -> Int {
    var index = text.utf16.count
    for character in text.reversed() {
        guard character.isLineSeparator || character.isTrailingSpace else { break }
        index -= character.utf16.count
    }
    return index
}

/// What is left of `piece` between the gaps, which are in the order of their beginnings. A scrap
/// beside a gap that is shorter than `margin` is not drawn.
private func clear(_ piece: (CGFloat, CGFloat), of gaps: [(CGFloat, CGFloat)],
                   margin: CGFloat) -> [(CGFloat, CGFloat)] {
    var from = piece.0
    var cut = false
    var found: [(CGFloat, CGFloat)] = []
    for gap in gaps where gap.1 > from && gap.0 < piece.1 {
        if gap.0 - from >= margin { found.append((from, gap.0)) }
        from = gap.1
        cut = true
    }
    if from < piece.1, !cut || piece.1 - from >= margin { found.append((from, piece.1)) }
    return found
}

internal func drawUnderlines(_ line: CTLine, _ placed: [PlacedGlyph], _ context: CGContext, member: String) {
    guard line.attributes.contains(where: { $0.underline != 0 }) else { return }
    let matrix = context.textMatrix
    let end = trailingStart(line.text)
    // Stretches of one style and offset, each with one geometry.
    var stretches: [[PlacedGlyph]] = []
    var previous: LineAttributes?
    for item in placed where item.glyph.face != nil && item.glyph.cluster < end {
        let asked = line.attributes[item.glyph.cluster]
        if asked.underline != previous?.underline || asked.baselineOffset != previous?.baselineOffset {
            stretches.append([])
        }
        stretches[stretches.count - 1].append(item)
        previous = asked
    }
    var rects: [(CGColor?, (origin: CGPoint, commands: [(UInt8, [CGPoint])]))] = []
    for stretch in stretches {
        let asked = stretch.map { line.attributes[$0.glyph.cluster] }
        guard asked[0].underline != 0 else { continue }
        let offset = asked[0].baselineOffset
        let thickness = asked.map { CTFontGetUnderlineThickness($0.font) }.max()!
        let position = asked.map { -CTFontGetUnderlinePosition($0.font) }.max()!
        let descent = asked.map { max(0, CTFontGetDescent($0.font) - offset) }.max()!
        guard let shape = UnderlineShape(style: asked[0].underline, thickness: thickness, position: position,
                                         offset: offset, descent: descent, member: member) else { continue }
        // A text matrix that scales both ways alike moves the underline and leaves its thickness;
        // it is observed with a plain single underline only.
        let scale = matrix.a
        guard matrix.b == 0, matrix.c == 0, matrix.d == scale, scale > 0,
              scale == 1 || shape.isSingle && shape.dashes == nil && offset == 0 else {
            nashiUnimplemented(member)
        }
        // Neighbors of one color are one rectangle, so that no seam shows between them.
        var colored: [(color: CGColor?, from: CGFloat, to: CGFloat)] = []
        for (item, asked) in zip(stretch, asked) {
            // Text in the context's colors is underlined in its stroke color.
            let color = asked.fromContext == true ? nil
                : drawnColor(asked.underlineColor, member: member)
                    ?? drawnColor(asked.foreground, member: member) ?? CGColor(gray: 0, alpha: 1)
            if let last = colored.last, last.color == color {
                colored[colored.count - 1].to = max(last.to, item.end)
            } else {
                colored.append((color, item.start, item.end))
            }
        }
        for band in shape.bands {
            // The underline skips what the glyphs put in its line's way.
            let middle = -(band.top + band.bottom) / 2
            var gaps: [(CGFloat, CGFloat)] = []
            for item in stretch {
                let glyph = item.glyph
                let at = CGAffineTransform(translationX: item.start + glyph.offset.x * glyph.scale,
                                           y: glyph.offset.y * glyph.scale + offset)
                let outline = line.attributes[glyph.cluster].font.outline(glyph.glyph, of: glyph.face, applying: at)
                if let covered = ink(outline, low: middle - band.margin / 2, high: middle + band.margin / 2) {
                    gaps.append((matrix.tx + covered.0 - band.margin, matrix.tx + covered.1 + band.margin))
                }
            }
            // No gap is observed under a scaling text matrix.
            guard scale == 1 || gaps.isEmpty else { nashiUnimplemented(member) }
            gaps.sort { $0.0 < $1.0 }
            // The stroke's middle moves with the text matrix and its thickness does not.
            let half = (band.bottom - band.top) / 2
            let center = matrix.ty - (band.top + half) * scale
            for (number, run) in colored.enumerated() {
                // A run of another color begins on the whole point its first glyph is drawn from,
                // over the one before it. Each ends on a whole point.
                var from = matrix.tx + run.from * scale
                if number > 0 { from = from.rounded(.down) }
                let to = (from + (run.to - run.from) * scale).rounded(.up)
                for dash in shape.painted(from: from, to: to, member: member) {
                    for piece in clear(dash, of: gaps, margin: band.margin) {
                        rects.append((run.color, (CGPoint(x: matrix.tx, y: matrix.ty + offset), [
                            (0, [CGPoint(x: piece.0, y: center - half)]), (1, [CGPoint(x: piece.1, y: center - half)]),
                            (1, [CGPoint(x: piece.1, y: center + half)]), (1, [CGPoint(x: piece.0, y: center + half)]),
                            (4, []),
                        ])))
                    }
                }
            }
        }
    }
    if !rects.isEmpty { nashiFillUnderlines(context, rects) }
}
