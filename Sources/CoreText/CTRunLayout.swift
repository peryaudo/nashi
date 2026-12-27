// SPDX-License-Identifier: Apache-2.0

// How a line's glyphs fall into runs: docs/spec/CoreText/Runs.md.
import CoreGraphics
import Foundation
internal import _FoundationICU
internal import CNashiICULink
internal import NashiRuntime
internal import NashiFontBackend

/// One glyph of a line in visual order.
internal struct RunGlyph {
    /// The glyph that stands for removed characters with nothing before them to join.
    static let deleted: CGGlyph = 0xFFFF

    var glyph: CGGlyph
    var face: FontFace
    var paint: TextPaint
    /// The pen before the glyph and what shaping moves it by, before the font matrix.
    var pen: CGFloat
    var step: CGFloat
    var offset: CGPoint
    /// The UTF-16 unit of the line's text the glyph comes from.
    var index: Int
    /// The embedding level: odd from right to left.
    var level: UInt8 = 0
    var rightToLeft: Bool { level % 2 == 1 }
    var isToken = false
    /// As in `VisualGlyph`.
    var hangs = false
    var trailing = false
    var cutFromShifted = false
}

private extension CTFont {
    var spaceGlyph: CGGlyph {
        CGGlyph(face.shape(" ", member: "CTLineGetGlyphRuns(_:)").first?.glyph ?? 0)
    }
}

private func isRightToLeft(_ scalar: Unicode.Scalar) -> Bool {
    let direction = swift_u_charDirection(UChar32(scalar.value))
    return [U_RIGHT_TO_LEFT, U_RIGHT_TO_LEFT_ARABIC].contains(direction)
}

/// The embedding level of every UTF-16 unit and of the paragraph, which its first strong
/// character gives the direction.
private func embeddingLevels(_ text: String, member: String) -> (units: [UInt8], paragraph: UInt8) {
    let units = Array(text.utf16)
    var status = U_ZERO_ERROR
    guard let bidi = swift_ubidi_open() else { nashiUnimplemented(member) }
    defer { swift_ubidi_close(bidi) }
    return units.withUnsafeBufferPointer { buffer in
        // 0xFE asks for the direction of the first strong character, left to right without one.
        swift_ubidi_setPara(bidi, buffer.baseAddress, Int32(buffer.count), 0xFE, nil, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue, let levels = swift_ubidi_getLevels(bidi, &status),
              status.rawValue <= U_ZERO_ERROR.rawValue else { nashiUnimplemented(member) }
        return (Array(UnsafeBufferPointer(start: levels, count: buffer.count)), swift_ubidi_getParaLevel(bidi))
    }
}

/// The controls that shaping removes and that keep a glyph without room.
private func isJoiner(_ scalar: Unicode.Scalar) -> Bool { scalar == "\u{200C}" || scalar == "\u{200D}" }

/// The controls that say which way text reads and have no glyph: the two marks and the override.
private func isDirectionMark(_ unit: UInt32) -> Bool { [0x200E, 0x200F, 0x202E].contains(unit) }

/// A glyph of a line that reads in both directions, in visual order.
internal struct VisualGlyph {
    /// Its cluster counts from the start of the line.
    var glyph: LineGlyph
    var level: UInt8
    /// White space at the left end of a right-to-left line, which stands before its origin.
    var hangs = false
    /// White space that ends a right-to-left line in the string, which is a run of its own, and
    /// whether shaping moved a glyph of the text it was shaped with.
    var trailing = false
    var cutFromShifted = false
}

internal extension CTLine {
    /// Whether the glyphs of the line may stand in another order than its characters.
    var isBidirectional: Bool {
        text.unicodeScalars.contains { isRightToLeft($0) || $0.value == 0x200F || $0.value == 0x202E }
    }

    /// Shapes each stretch of one level and one font by itself and puts the stretches in visual order.
    /// A separator is a stretch of its own, and a direction mark is in none but at the start.
    func visualGlyphs(member: String) -> [VisualGlyph] {
        let levels = embeddingLevels(text, member: member)
        let units = Array(text.utf16)
        func isSeparator(_ unit: Int) -> Bool {
            Unicode.Scalar(units[unit]).map { Character($0).isLineSeparator } ?? false
        }
        let isMark = { (unit: Int) in isDirectionMark(UInt32(units[unit])) }
        let trailing = levels.paragraph % 2 == 1
            ? (0..<units.count).reversed().prefix { units[$0] == 0x20 || isSeparator($0) }.count : 0
        var stretches: [(range: Range<Int>, level: UInt8)] = []
        var start = 0
        for end in 1...max(1, units.count) where end == units.count || levels.units[end] != levels.units[start]
            || attributes[end].font != attributes[start].font
            || isSeparator(start) || isSeparator(end) || isMark(start) || isMark(end) {
            // With nothing before it to join, a mark at the start takes a glyph.
            if !isMark(start) || start == 0 {
                stretches.append((start..<end, levels.units[start]))
            }
            start = end
        }
        // Rule L2 of the bidirectional algorithm, over the stretches.
        let highest = stretches.map(\.level).max() ?? 0
        for level in stride(from: highest, through: 1, by: -1) {
            var first = 0
            while first < stretches.count {
                var last = first
                while last < stretches.count && stretches[last].level >= level { last += 1 }
                if last > first { stretches[first..<last].reverse() }
                first = last + 1
            }
        }
        var found: [VisualGlyph] = []
        for stretch in stretches {
            let lower = stretch.range.lowerBound
            var glyphs: [LineGlyph]
            if isMark(lower) {
                let font = attributes[lower].font
                glyphs = [LineGlyph(cluster: lower, glyph: UInt32(RunGlyph.deleted), face: font.face, units: 0,
                                    scale: font.scale, spacing: 0, adjustment: 0, offset: .zero)]
            } else if isSeparator(lower) {
                glyphs = [LineGlyph(cluster: lower, glyph: 0, face: nil, units: 0, scale: 0,
                                    spacing: attributes[lower].spacing, adjustment: 0, offset: .zero)]
            } else {
                let part = String(decoding: units[stretch.range], as: UTF16.self)
                let rightToLeft = stretch.level % 2 == 1
                glyphs = shapeLine(part, Array(attributes[stretch.range]), rightToLeft: rightToLeft, member: member)
                for place in glyphs.indices { glyphs[place].cluster += lower }
                for unit in stretch.range where Unicode.Scalar(units[unit]).map(isJoiner) == true {
                    let font = attributes[unit].font
                    let place = glyphs.firstIndex { rightToLeft ? $0.cluster < unit : $0.cluster > unit }
                    glyphs.insert(LineGlyph(cluster: unit, glyph: UInt32(font.spaceGlyph), face: font.face,
                                            units: 0, scale: font.scale, spacing: 0, adjustment: 0,
                                            offset: .zero), at: place ?? glyphs.count)
                }
            }
            // The white space that ends the string is cut off after shaping.
            let shifted = glyphs.contains { $0.offset != .zero }
            found += glyphs.map {
                let ends = $0.cluster >= units.count - trailing
                return VisualGlyph(glyph: $0, level: stretch.level, trailing: ends,
                                   cutFromShifted: ends && shifted)
            }
        }
        if levels.paragraph % 2 == 1 {
            for place in found.indices {
                let unit = found[place].glyph.cluster
                guard units[unit] == 0x20 || isSeparator(unit) else { break }
                found[place].hangs = true
            }
        }
        return found
    }
}

private extension CTLine {
    /// The glyphs of a line shaped from its text, and the pen behind the last.
    func shapedRunGlyphs(member: String) -> ([RunGlyph], end: CGFloat) {
        guard let font, !attributes.isEmpty else { return ([], 0) }
        let scalars = text.unicodeScalars
        // Half a surrogate pair, explicit directions but the override, and the emoji font that the
        // presentation selector asks of an emoji are not recorded or not here.
        guard !cuts, !scalars.contains(where: { scalar in
            (0x202A...0x202D).contains(scalar.value) || (0x2066...0x2069).contains(scalar.value)
        }), !text.contains(where: {
            $0.unicodeScalars.contains("\u{FE0F}") && $0.unicodeScalars.first?.properties.isEmoji == true
        }) else { nashiUnimplemented(member) }
        // The oracle gives a joiner that the font lacks, with its character, a font that is not here.
        var unit = 0
        for scalar in scalars {
            guard !isJoiner(scalar) || attributes[unit].font.isSystem
                    || attributes[unit].font.face.nominalGlyph(scalar.value) != nil else { nashiUnimplemented(member) }
            unit += scalar.utf16.count
        }
        var glyphs: [RunGlyph] = []
        var pen = Pen()
        func append(_ shaped: LineGlyph) {
            let index = shaped.cluster
            let asked = attributes[index]
            let start = pen.x
            pen.advance(shaped)
            // A separator has the space's glyph.
            glyphs.append(RunGlyph(
                glyph: shaped.face == nil ? asked.font.spaceGlyph : CGGlyph(shaped.glyph),
                face: shaped.face ?? asked.font.face, paint: paints[index], pen: start, step: pen.x - start,
                offset: CGPoint(x: shaped.offset.x * shaped.scale, y: shaped.offset.y * shaped.scale),
                index: index))
        }
        if text.contains("\t") {
            guard !scalars.contains(where: { isRightToLeft($0) || Character($0).isLineSeparator
                || isDirectionMark($0.value) }) else { nashiUnimplemented(member) }
            for shaped in font.lineGlyphs(text, following: following, style: paragraph, tabOrigin: tabOrigin,
                                          member: member) {
                append(LineGlyph(cluster: shaped.cluster, glyph: shaped.glyph, face: font.face,
                                 units: shaped.advance, scale: font.scale, spacing: 0,
                                 adjustment: shaped.adjustment, offset: shaped.offset))
            }
            insertInvisible(into: &glyphs, end: pen.x)
        } else if isBidirectional {
            // What other removed characters do beside right-to-left text is not recorded.
            guard !scalars.contains(where: {
                $0.properties.isDefaultIgnorableCodePoint && !isJoiner($0) && !isDirectionMark($0.value)
            }) else { nashiUnimplemented(member) }
            for item in visualGlyphs(member: member) {
                append(item.glyph)
                glyphs[glyphs.count - 1].level = item.level
                glyphs[glyphs.count - 1].hangs = item.hangs
                glyphs[glyphs.count - 1].trailing = item.trailing
                glyphs[glyphs.count - 1].cutFromShifted = item.cutFromShifted
            }
            // What hangs stands before the line's origin.
            let hanging = glyphs.filter(\.hangs).reduce(0) { $0 + $1.step }
            for place in glyphs.indices { glyphs[place].pen -= hanging }
        } else {
            for shaped in shapeLine(text, attributes, following: followingRun, member: member) {
                append(shaped)
            }
            insertInvisible(into: &glyphs, end: pen.x)
        }
        reindex(&glyphs)
        // What hangs before a right-to-left line is not part of where its pen ends.
        return (glyphs, pen.x - glyphs.filter(\.hangs).reduce(0) { $0 + $1.step })
    }

    /// The glyphs that take no room: a joiner's, and the one for removed characters at the start.
    private func insertInvisible(into glyphs: inout [RunGlyph], end: CGFloat) {
        var inserted: [(index: Int, glyph: CGGlyph)] = []
        var index = 0
        for scalar in text.unicodeScalars {
            if isJoiner(scalar) { inserted.append((index, attributes[index].font.spaceGlyph)) }
            index += scalar.utf16.count
        }
        if text.first(where: { !$0.isLineSeparator })?.isStandingRemoved == true {
            inserted.insert((0, RunGlyph.deleted), at: 0)
        }
        for item in inserted {
            let place = glyphs.firstIndex { $0.index > item.index } ?? glyphs.count
            glyphs.insert(RunGlyph(
                glyph: item.glyph, face: attributes[item.index].font.face, paint: paints[item.index],
                pen: place < glyphs.count ? glyphs[place].pen : end, step: 0, offset: .zero,
                index: item.index), at: place)
        }
    }

    /// Shaping counts every glyph of a cluster from its first character. In a run the first has
    /// that index and the others those of the cluster's last characters.
    private func reindex(_ glyphs: inout [RunGlyph]) {
        var characters: [Int] = []
        var index = 0
        for scalar in text.unicodeScalars {
            if !scalar.properties.isDefaultIgnorableCodePoint { characters.append(index) }
            index += scalar.utf16.count
        }
        let starts = Set(glyphs.map(\.index)).sorted()
        var place = 0
        while place < glyphs.count {
            var last = place
            while last + 1 < glyphs.count && glyphs[last + 1].index == glyphs[place].index { last += 1 }
            let cluster = glyphs[place].index
            let next = starts.first { $0 > cluster } ?? index
            let own = characters.filter { $0 >= cluster && $0 < next }
            let count = last - place + 1
            if count > 1 && own.count >= count {
                // Right to left, the first of a cluster stands rightmost.
                let logical = glyphs[place].rightToLeft ? Array((place...last).reversed()) : Array(place...last)
                for (order, glyph) in logical.enumerated().dropFirst() {
                    glyphs[glyph].index = own[own.count - count + order]
                }
            }
            place = last + 1
        }
    }

    /// The glyphs of a truncated or justified line, and the pen behind the last.
    func composedRunGlyphs(_ composition: LineComposition, member: String) -> ([RunGlyph], end: CGFloat) {
        var glyphs: [RunGlyph] = []
        var origin: CGFloat = 0
        for group in composition.groups {
            defer { origin += group.advance }
            guard group.glyphCount > 0, let paint = group.paint else { continue }
            let font = paint.attributes.font
            let index = group.pieces.map(\.start).min() ?? 0
            // A separator has the space's glyph.
            if group.glyphs.isEmpty {
                glyphs.append(RunGlyph(glyph: font.spaceGlyph, face: font.face, paint: paint, pen: origin,
                                       step: group.advance, offset: .zero, index: index,
                                       isToken: group.isToken))
            }
            for (place, item) in group.glyphs.enumerated() {
                let next = place + 1 < group.glyphs.count ? group.glyphs[place + 1].x : group.advance
                glyphs.append(RunGlyph(
                    glyph: CGGlyph(item.glyph.glyph), face: item.font.face, paint: paint, pen: origin + item.x,
                    step: next - item.x,
                    offset: CGPoint(x: item.glyph.offset.x * item.font.scale,
                                    y: item.glyph.offset.y * item.font.scale),
                    index: index, isToken: group.isToken))
            }
        }
        // A justified line ends at its width, which its last trailing space can reach beyond.
        return (glyphs, width.isFinite ? width : origin)
    }
}

internal extension CTLine {
    func glyphRuns(member: String) -> [CTRun] {
        guard paragraph?.baseWritingDirection != 1 else { nashiUnimplemented(member) }
        let (glyphs, end) = composition.map { composedRunGlyphs($0, member: member) }
            ?? shapedRunGlyphs(member: member)
        guard let matrix = glyphs.first?.paint.attributes.font.matrix else { return [] }
        let isIdentity = matrix.a == 1 && matrix.b == 0 && matrix.c == 0 && matrix.d == 1
        // A position is what the matrix takes to the glyph's place, and nothing for a font without
        // a width. A mark's offset under a matrix with a b is not recorded.
        let isFlat = matrix.a == 0 && matrix.d == 0
        let determinant = matrix.a * matrix.d - matrix.b * matrix.c
        guard isFlat || matrix.b == 0
                || determinant != 0 && glyphs.allSatisfy({ $0.offset == .zero }) else {
            nashiUnimplemented(member)
        }
        let positions = glyphs.map { glyph in
            if isFlat { return CGPoint.zero }
            let along = matrix.b == 0 ? CGPoint(x: glyph.pen, y: 0)
                : CGPoint(x: glyph.pen * matrix.a * matrix.d / determinant,
                          y: -glyph.pen * matrix.a * matrix.b / determinant)
            return CGPoint(x: along.x + glyph.offset.x,
                           y: along.y + glyph.offset.y + glyph.paint.attributes.baselineOffset)
        }
        // An advance leads to the next glyph's place, without the baseline offsets.
        let advances = glyphs.indices.map { place in
            let glyph = glyphs[place]
            let next = place + 1 < glyphs.count ? (glyphs[place + 1].pen, glyphs[place + 1].offset) : (end, .zero)
            return CGSize(width: (next.0 + next.1.x - glyph.pen - glyph.offset.x) * matrix.a,
                          height: (next.1.y - glyph.offset.y) * matrix.d)
        }
        // Where each index of a shaped line ends: at the next one any glyph has.
        let length = composition == nil ? text.utf16.count : 0
        // A direction mark before other glyphs' characters begins the range of the run behind it.
        let highest = glyphs.map(\.index).max() ?? 0
        let marks = Set(text.utf16.enumerated().filter {
            isDirectionMark(UInt32($0.element)) && $0.offset < highest
        }.map(\.offset)).subtracting(glyphs.map(\.index))
        let starts = Set(glyphs.map(\.index)).union(marks).sorted()
        var runs: [CTRun] = []
        var first = 0
        for last in glyphs.indices {
            let glyph = glyphs[last]
            if last + 1 < glyphs.count {
                let next = glyphs[last + 1]
                if next.face === glyph.face && next.level == glyph.level
                    && next.isToken == glyph.isToken && next.trailing == glyph.trailing
                    && next.paint.source == glyph.paint.source { continue }
            }
            let own = glyphs[first...last]
            var low = own.map(\.index).min() ?? 0
            let high = own.map(\.index).max() ?? 0
            while composition == nil && marks.contains(low - 1) { low -= 1 }
            var upper = starts.first { $0 > high } ?? length
            if let composition {
                let pieces = composition.groups.flatMap(\.pieces)
                upper = own.map { item in pieces.filter { $0.start == item.index }.map(\.end).max() ?? item.index }
                    .max() ?? low
                // A token that ends the line stands for all that the line lost.
                if glyph.isToken && last == glyphs.count - 1 { upper = composition.sourceLength ?? upper }
            }
            var status: CTRunStatus = []
            if glyph.rightToLeft { status.insert(.rightToLeft) }
            if !isIdentity { status.insert(.hasNonIdentityMatrix) }
            // A run with a glyph that shaping moves has a bit that has no name.
            if own.contains(where: { $0.offset != .zero || $0.cutFromShifted }) {
                status.insert(CTRunStatus(rawValue: 16))
            }
            runs.append(CTRun(
                own.map { item in
                    var item = item
                    item.index += range.location
                    return item
                }, positions: Array(positions[first...last]), advances: Array(advances[first...last]),
                baseAdvances: own.map { CGSize(width: $0.step * matrix.a, height: 0) },
                range: CFRangeMake(range.location + low, upper - low), status: status, line: self))
            first = last + 1
        }
        return runs
    }
}
