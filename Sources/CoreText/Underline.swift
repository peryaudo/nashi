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
    var top: CGFloat
    var bottom: CGFloat
    /// The points the line is counted as, which it keeps clear of glyphs on either side.
    let margin: CGFloat
}

private struct UnderlineShape {
    var bands: [UnderlineBand]
    /// Lengths on and off in turn, counted from x zero.
    let dashes: [CGFloat]?
    /// Whether the style is `single`, with or without a pattern.
    let isSingle: Bool
    /// The pixels of a point, which dashes are rounded to.
    let device: CGFloat

    /// `thickness` is the font's, and `position` how far below the baseline it puts an underline.
    /// `offset` is the baseline offset of the text and `descent` what the text then has below the
    /// line's baseline; `fontDescent` is the font's own. `device` is how many pixels the context
    /// makes of a point, over both directions: the lines are worked out in pixels and given in
    /// points. Nil where the style draws nothing.
    init?(style: Int32, thickness: CGFloat, position: CGFloat, offset: CGFloat, descent: CGFloat,
          fontDescent: CGFloat, device: CGFloat, member: String) {
        // A turned context's factor is 1 but for the last digits.
        let device = abs(device - 1) < 1e-9 ? 1 : device
        // The low four bits are the style, three more the pattern; the rest change nothing.
        let code = style & 0xF
        let double = code >= 8 && code < 15
        let lines = code & 7
        guard code != 0, code != 6, code != 7, code != 15 else { return nil }
        // A double line of no multiple takes no pattern.
        let pattern = code == 8 ? 0 : style & 0x700
        guard double || lines <= 5 else { nashiUnimplemented(member) }
        isSingle = code == 1
        self.device = device
        let exact = thickness
        let thickness = thickness * device, position = position * device
        let offset = offset * device, descent = descent * device
        let whole = thickness.rounded(.up)
        let points = thickness.rounded()
        let unit: CGFloat
        if isSingle {
            // A stroke one and a half thicknesses below the baseline, counted in whole pixels,
            // or as much lower as ends at the font's position. A raised text takes it up, but
            // not above the descent left to the line, nor above the baseline. It is as wide as
            // the font's thickness, in whole pixels where the context scales.
            let drawn = device == 1 ? exact : whole
            let center = max(1.5 * whole, position.rounded(.down) - whole / 2)
            // An offset moves the position before it is taken to a whole pixel.
            let shifted = max(1.5 * whole - offset, (position - offset).rounded(.down) - whole / 2)
            let moved = max(shifted, min(descent.rounded(.down) - whole / 2, center - 2 * device), 0)
            bands = [UnderlineBand(top: moved - drawn / 2, bottom: moved + drawn / 2, margin: whole)]
            unit = whole
        } else {
            guard offset <= 0 else { nashiUnimplemented(member) }
            let width: CGFloat
            let gap: CGFloat
            let height: CGFloat
            // The descent's double line is observed in a context of points only.
            guard code != 8 || device == 1 else { nashiUnimplemented(member) }
            if double {
                // The double of no multiple has lines a quarter of the font's descent wide. A
                // multiple counts only where the thickness is more than a point.
                let multiple = points > 1 ? CGFloat(lines) : 1
                width = lines == 0 ? fontDescent / 4 : (0.75 * multiple * thickness).rounded()
                // The gap is as wide as a line, but a point less than the thickness at most.
                gap = lines == 0 ? width : min(width, max(0, (multiple * thickness).rounded() - 1))
                height = 2 * width + gap
                unit = width
            } else {
                gap = 0
                // `thick` gains the font's position, up to a point, where the font is thick enough.
                width = lines == 2 ? (2 * thickness + max(0, min(position, 1, points - 1))).rounded(.down)
                    : (CGFloat(lines) * thickness).rounded(.down)
                height = width.rounded(.up)
                unit = width / CGFloat(lines)
            }
            let top = max(whole, position.rounded(.down) - height) - offset
            // The second line of a double of no multiple begins on a whole point.
            let tops = double ? [top, top + width + gap] : [top]
            bands = tops.enumerated().map { index, begins in
                UnderlineBand(top: double && lines == 0 && index == 1 ? begins.rounded() : begins,
                              bottom: begins + width, margin: width.rounded(.up))
            }
            // A context's scale also spreads the two lines from the middle between them.
            if double, device != 1 {
                let apart = (device - 1) * (width + gap) / 2
                bands[0].top -= apart
                bands[0].bottom -= apart
                bands[1].top += apart
                bands[1].bottom += apart
            }
        }
        bands = bands.map {
            UnderlineBand(top: $0.top / device, bottom: $0.bottom / device, margin: $0.margin / device)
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
        guard lines == 1 || lines == 2 else { nashiUnimplemented(member) }
        dashes = measures.map { $0 * unit / device }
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
                // A dash covers every pixel it enters; the last digits of a product do not count.
                let first = max((start * device + 1e-6).rounded(.down) / device, from)
                let last = min(((start + length) * device - 1e-6).rounded(.up) / device, to)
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
/// beside a gap that is shorter than two thirds of `margin` is not drawn.
private func clear(_ piece: (CGFloat, CGFloat), of gaps: [(CGFloat, CGFloat)],
                   margin: CGFloat) -> [(CGFloat, CGFloat)] {
    var from = piece.0
    var cut = false
    var found: [(CGFloat, CGFloat)] = []
    for gap in gaps where gap.1 > from && gap.0 < piece.1 {
        if gap.0 - from >= margin * 2 / 3 { found.append((from, gap.0)) }
        from = gap.1
        cut = true
    }
    if from < piece.1, !cut || piece.1 - from >= margin * 2 / 3 { found.append((from, piece.1)) }
    return found
}

internal func drawUnderlines(_ line: CTLine, _ placed: [PlacedGlyph], _ context: CGContext, member: String) {
    guard line.attributes.contains(where: { $0.underline != 0 }) else { return }
    let matrix = context.textMatrix
    let end = trailingStart(line.text)
    // Stretches of one style, each with one geometry.
    var stretches: [[PlacedGlyph]] = []
    var previous: Int32?
    for item in placed where item.glyph.face != nil && item.glyph.cluster < end {
        let style = line.attributes[item.glyph.cluster].underline
        if style != previous { stretches.append([]) }
        stretches[stretches.count - 1].append(item)
        previous = style
    }
    let ctm = context.ctm
    let device = abs(ctm.a * ctm.d - ctm.b * ctm.c).squareRoot()
    // A context that flattens the plane shows nothing.
    guard device > 0, device.isFinite else { return }
    var rects: [(CGColor?, (origin: CGPoint, commands: [(UInt8, [CGPoint])]))] = []
    for stretch in stretches {
        let asked = stretch.map { line.attributes[$0.glyph.cluster] }
        guard asked[0].underline != 0 else { continue }
        // Each run places the underline by its own font and offset; the stretch takes the lowest
        // place and the widest lines.
        var found: UnderlineShape?
        for attributes in asked {
            let font = attributes.font
            let offset = attributes.baselineOffset
            guard let next = UnderlineShape(
                style: attributes.underline, thickness: CTFontGetUnderlineThickness(font),
                position: -CTFontGetUnderlinePosition(font), offset: offset,
                descent: max(0, CTFontGetDescent(font) - offset), fontDescent: CTFontGetDescent(font),
                device: device, member: member) else { break }
            guard let last = found else {
                found = next
                continue
            }
            var merged = next.bands[0].margin > last.bands[0].margin ? next : last
            for (index, band) in merged.bands.enumerated() {
                let center = max(next.bands[index].top + next.bands[index].bottom,
                                 last.bands[index].top + last.bands[index].bottom) / 2
                let half = (band.bottom - band.top) / 2
                merged.bands[index].top = center - half
                merged.bands[index].bottom = center + half
            }
            found = merged
        }
        guard let shape = found else { continue }
        // A text matrix that scales both ways alike moves the underline and leaves its thickness;
        // it is observed with a plain single underline only.
        let scale = matrix.a
        guard matrix.b == 0, matrix.c == 0, matrix.d == scale, scale > 0,
              scale == 1 || shape.isSingle && shape.dashes == nil && asked.allSatisfy({ $0.baselineOffset == 0 }) else {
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
                                           y: glyph.offset.y * glyph.scale
                                               + line.attributes[glyph.cluster].baselineOffset)
                let outline = line.attributes[glyph.cluster].font.outline(glyph.glyph, of: glyph.face, applying: at)
                if let covered = ink(outline, low: middle - band.margin / 2, high: middle + band.margin / 2) {
                    gaps.append((matrix.tx + covered.0 - band.margin, matrix.tx + covered.1 + band.margin))
                }
            }
            // No gap is observed under a scaling text matrix.
            guard scale == 1 || gaps.isEmpty else { nashiUnimplemented(member) }
            gaps.sort { $0.0 < $1.0 }
            // The stroke's middle moves with the text matrix and its thickness does not. A pixel
            // the underline covers by just half stays on the ground's side, so each edge is drawn
            // a 256th of a pixel in.
            let inset = 1 / (256 * device)
            let half = (band.bottom - band.top) / 2
            let center = matrix.ty - (band.top + half) * scale
            let reach = half - inset
            for (number, run) in colored.enumerated() {
                // A run of another color begins on the whole point its first glyph is drawn from,
                // over the one before it. Its width is counted in whole points from a whole point.
                var from = matrix.tx + run.from * scale
                if number > 0 { from = from.rounded(.down) }
                let to = from.rounded(.up) + ((run.to - run.from) * scale).rounded(.up)
                for dash in shape.painted(from: from, to: to, member: member) {
                    for piece in clear(dash, of: gaps, margin: band.margin) {
                        let left = piece.0 + inset, right = piece.1 - inset
                        rects.append((run.color, (CGPoint(x: matrix.tx, y: matrix.ty), [
                            (0, [CGPoint(x: left, y: center - reach)]), (1, [CGPoint(x: right, y: center - reach)]),
                            (1, [CGPoint(x: right, y: center + reach)]), (1, [CGPoint(x: left, y: center + reach)]),
                            (4, []),
                        ])))
                    }
                }
            }
        }
    }
    if !rects.isEmpty { nashiFillUnderlines(context, rects) }
}
