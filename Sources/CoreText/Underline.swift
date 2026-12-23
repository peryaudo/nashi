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

/// The bands of an underline, as points below the baseline, and the dashes along it.
private struct UnderlineShape {
    let bands: [(top: CGFloat, bottom: CGFloat)]
    /// Lengths on and off in turn, and how far into them the underline starts.
    let dashes: (lengths: [CGFloat], phase: CGFloat)?

    /// `thickness` is the font's, and `position` how far below the baseline it puts an underline.
    /// Nil where the style draws nothing.
    init?(style: Int32, thickness: CGFloat, position: CGFloat, member: String) {
        let lines = style & 0xF
        let pattern = style & ~0xF
        guard lines != 0 else { return nil }
        let unit = thickness.rounded(.up)
        let width: CGFloat
        let height: CGFloat
        switch lines {
        case 1, 2:
            width = (CGFloat(lines) * thickness).rounded(.up)
            height = width
        case 9:
            // A double line with dots draws nothing.
            if pattern == 0x100 { return nil }
            width = (0.75 * thickness).rounded()
            height = 3 * width
        default: nashiUnimplemented(member)
        }
        // It hangs one thickness below the baseline, or lower so as to reach the font's position.
        let top = max(unit, position.rounded(.down) - height)
        bands = lines == 9 ? [(top, top + width), (top + height - width, top + height)] : [(top, top + height)]
        guard pattern != 0 else {
            dashes = nil
            return
        }
        guard lines == 1 else { nashiUnimplemented(member) }
        let measures: ([CGFloat], CGFloat)
        switch pattern {
        case 0x100: measures = ([3, 3], 2)
        case 0x200: measures = ([9, 5], 1)
        case 0x300: measures = ([9, 3, 3, 3], 1)
        case 0x400: measures = ([9, 3, 3, 3, 3, 3], 1)
        default: nashiUnimplemented(member)
        }
        dashes = (measures.0.map { $0 * unit }, measures.1 * unit)
    }

    /// The stretches of `from..<to` that are painted.
    func painted(from: CGFloat, to: CGFloat, member: String) -> [(CGFloat, CGFloat)] {
        guard let dashes else { return [(from, to)] }
        let period = dashes.lengths.reduce(0, +)
        // A bound on the work of a line of any width.
        guard period > 0, (to - from) / period < 100_000 else { nashiUnimplemented(member) }
        var found: [(CGFloat, CGFloat)] = []
        var start = from - dashes.phase
        while start < to {
            for (index, length) in dashes.lengths.enumerated() {
                if index % 2 == 0, min(start + length, to) > max(start, from) {
                    found.append((max(start, from), min(start + length, to)))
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
        // Neither a scaled or turned text matrix nor a raised underline is explained.
        guard matrix.a == 1, matrix.b == 0, matrix.c == 0, matrix.d == 1, asked[0].baselineOffset <= 0 else {
            nashiUnimplemented(member)
        }
        let thickness = asked.map { CTFontGetUnderlineThickness($0.font) }.max()!
        let position = asked.map { -CTFontGetUnderlinePosition($0.font) }.max()!
        guard let shape = UnderlineShape(style: asked[0].underline, thickness: thickness, position: position,
                                         member: member) else { continue }
        // The underline skips what the glyphs put in its way, by its own height on either side.
        let low = -shape.bands.last!.bottom, high = -shape.bands[0].top
        let margin = shape.bands.last!.bottom - shape.bands[0].top
        var gaps: [(CGFloat, CGFloat)] = []
        for item in stretch {
            let glyph = item.glyph
            let at = CGAffineTransform(translationX: item.start + glyph.offset.x * glyph.scale,
                                       y: glyph.offset.y * glyph.scale)
            let outline = line.attributes[glyph.cluster].font.outline(glyph.glyph, of: glyph.face, applying: at)
            if let covered = ink(outline, low: low, high: high) {
                gaps.append((covered.0 - margin, covered.1 + margin))
            }
        }
        gaps.sort { $0.0 < $1.0 }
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
        let whole = shape.painted(from: stretch[0].start, to: stretch.map(\.end).max()!, member: member)
        let origin = CGPoint(x: matrix.tx, y: matrix.ty + asked[0].baselineOffset)
        for (number, run) in colored.enumerated() {
            // A run of another color begins on the whole point its first glyph is drawn from, over
            // the one before it, so that no seam shows between them.
            let start = number == 0 ? run.from : (origin.x + run.from).rounded(.down) - origin.x
            for dash in whole {
                var from = max(dash.0, start)
                let to = min(dash.1, run.to)
                var pieces: [(CGFloat, CGFloat)] = []
                for gap in gaps where gap.1 > from && gap.0 < to {
                    if gap.0 > from { pieces.append((from, gap.0)) }
                    from = gap.1
                }
                if from < to { pieces.append((from, to)) }
                for piece in pieces {
                    for band in shape.bands {
                        let left = origin.x + piece.0, right = origin.x + piece.1
                        let top = origin.y - band.top, bottom = origin.y - band.bottom
                        rects.append((run.color, (origin, [
                            (0, [CGPoint(x: left, y: bottom)]), (1, [CGPoint(x: right, y: bottom)]),
                            (1, [CGPoint(x: right, y: top)]), (1, [CGPoint(x: left, y: top)]), (4, []),
                        ])))
                    }
                }
            }
        }
    }
    if !rects.isEmpty { nashiFillUnderlines(context, rects) }
}
