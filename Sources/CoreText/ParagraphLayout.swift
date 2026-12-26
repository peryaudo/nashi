// SPDX-License-Identifier: Apache-2.0

// What a paragraph style does to lines: docs/spec/CoreText/ParagraphStyles.md, "Recorded layout".
import CoreGraphics
import Foundation
internal import _FoundationICU
internal import CNashiICULink
internal import NashiFontBackend
internal import NashiRuntime

/// The paragraph separators; other hard breaks end a line and not the paragraph.
private let paragraphSeparators: Set<UInt16> = [0x0A, 0x0D, 0x2029]

extension CTFont {
    /// The glyphs of a line's visible text. A tab's glyph is a space that takes the pen to its
    /// stop. The stops are measured from where `tabOrigin` is counted from.
    internal func lineGlyphs(_ text: String, following: String = "", style: HostParagraphStyle?,
                             tabOrigin: CGFloat, member: String) -> [ShapedGlyph] {
        guard text.contains("\t") else { return face.shape(text, following: following, member: member) }
        guard hasIdentityMatrix, let space = face.shape(" ", member: member).first else { nashiUnimplemented(member) }
        let stops = (style?.tabStops ?? HostParagraphStyle.defaultTabStops).enumerated()
            .sorted { ($0.element.location, $0.offset) < ($1.element.location, $1.offset) }.map(\.element)
        let interval = style?.defaultTabInterval ?? 0
        let rightToLeft = style?.baseWritingDirection == 1
        let parts = text.split(separator: "\t", omittingEmptySubsequences: false).map(String.init)
        func after(_ number: Int) -> String { number == parts.count - 1 ? following : "" }
        func width(_ text: String, following: String = "") -> CGFloat {
            face.shape(text, following: following, member: member).reduce(0) { $0 + $1.advance } * scale
        }
        /// Where the pen goes for the tab in front of the `number`th part.
        func target(_ number: Int, pen: CGFloat) -> CGFloat {
            var stop = stops.first { $0.location > pen }
            if stop == nil && interval != 0 {
                guard interval.isFinite else { nashiUnimplemented(member) }
                // Past the last stop the interval repeats from it. A negative one leads back.
                let last = stops.last?.location ?? 0
                stop = .init(alignment: 0, location: last + (((pen - last) / interval).rounded(.down) + 1) * interval)
            }
            guard let stop else { return pen }
            guard stop.location.isFinite else { nashiUnimplemented(member) }
            let part = parts[number]
            if let terminators = stop.terminators {
                guard !rightToLeft else { nashiUnimplemented(member) }
                // The middle of the first terminator stands at the stop; without one the column ends there.
                if let end = part.firstIndex(where: { $0.unicodeScalars.contains(where: { terminators.contains($0) }) }) {
                    let before = width(String(part[..<end]), following: String(part[end]))
                    return max(pen, stop.location - before - width(String(part[end])) / 2)
                }
                return max(pen, stop.location - width(part, following: after(number)))
            }
            var alignment = stop.alignment
            guard alignment <= 4 else { nashiUnimplemented(member) }
            // A right-to-left line is laid out from its right edge, where left and right change places.
            if rightToLeft && alignment != 2 { alignment = alignment == 1 ? 0 : 1 }
            switch alignment {
            case 1: return max(pen, stop.location - width(part, following: after(number)))
            case 2: return max(pen, stop.location - width(part, following: after(number)) / 2)
            default: return stop.location
            }
        }
        var glyphs: [ShapedGlyph] = []
        var pen = tabOrigin
        var offset = 0
        for (number, part) in parts.enumerated() {
            if number > 0 {
                let next = target(number, pen: pen)
                glyphs.append(ShapedGlyph(glyph: space.glyph, cluster: offset, advance: (next - pen) / scale,
                                          adjustment: 0, offset: .zero))
                pen = next
                offset += 1
            }
            for var glyph in face.shape(part, following: after(number), member: member) {
                glyph.cluster += offset
                pen += glyph.advance * scale
                glyphs.append(glyph)
            }
            offset += part.utf16.count
        }
        return glyphs
    }
}

extension CTLine {
    /// The offsets of a line in which a tab leads the pen back: the caret edges are then those of
    /// the glyphs in the order of their places, and each index takes the edge of its own character.
    internal func backwardTabOffsets(member: String) -> [CGFloat]? {
        guard composition == nil, text.contains("\t"),
              glyphs(member: member).contains(where: { $0.advance < 0 }) else { return nil }
        return offsetTable(LineComposition(groups(member: member)).caretUnits(member: member))
    }

    private func offsetTable(_ units: [CaretUnit]) -> [CGFloat] {
        var table = [CGFloat](repeating: 0, count: text.utf16.count + 1)
        for unit in units {
            for index in unit.start..<min(unit.end, table.count) {
                table[index] = index == unit.start ? unit.leading : unit.trailing
            }
        }
        table[table.count - 1] = units.max { $0.start < $1.start }?.trailing ?? 0
        return table
    }

    internal func glyphPathShift(member: String) -> CGFloat {
        guard let options = paragraph?.lineBoundsOptions, options & CTLineBoundsOptions.useGlyphPathBounds.rawValue != 0,
              let font, let first = composition == nil ? glyphs(member: member).first : nil else { return 0 }
        return font.face.inkBox(first.glyph, member: member).x * font.scale
    }

    /// The offsets of this line under a right-to-left base direction. Its characters stand in the
    /// order of the bidirectional algorithm, from where the line without its trailing white space
    /// starts; that white space hangs to the left. A justified line does not hang it: the first of
    /// its spaces answers 0 and what follows half a space, up to a hard break.
    /// Gives a line of a right-to-left paragraph its caret offsets.
    internal func placeRightToLeftCarets(member: String) {
        guard paragraph?.baseWritingDirection == 1 else { return }
        rightToLeftOffsets = offsetsRightToLeft(member: member)
    }

    private func offsetsRightToLeft(member: String) -> [CaretOffset] {
        let units = leftToRightCaretUnits(member: member).sorted { $0.start < $1.start }
        let levels = bidiLevels(text, member: member)
        var order = Array(units.indices)
        let level = units.map { levels[$0.start] }
        for current in stride(from: level.max() ?? 1, through: 1, by: -1) {
            var start = 0
            while start < order.count {
                guard level[order[start]] >= current else {
                    start += 1
                    continue
                }
                var end = start
                while end < order.count && level[order[end]] >= current { end += 1 }
                order[start..<end].reverse()
                start = end
            }
        }
        let characters = Array(text.utf16).map { Unicode.Scalar($0).map(Character.init) }
        var broken = characters.count
        while broken > 0 && characters[broken - 1]?.isLineSeparator == true { broken -= 1 }
        var trailing = broken
        while trailing > 0 && characters[trailing - 1]?.isTrailingSpace == true { trailing -= 1 }
        // Justification leaves a composed line. Its trailing white space has no advance and stands
        // at the left end, where each caret is halfway between the natural edges beside it.
        let justified = composition != nil
        let glyphs = justified || broken < characters.count ? styledGlyphs(member: member) : []
        func natural(_ unit: CaretUnit) -> CGFloat {
            glyphs.filter { $0.cluster == unit.start }.reduce(0) { $0 + $1.units * $1.scale }
        }
        func width(_ unit: CaretUnit) -> CGFloat {
            justified && unit.start >= trailing ? 0 : unit.trailing - unit.leading
        }
        var x = -units.filter { $0.start >= trailing }.reduce(0) { $0 + width($1) }
        let left = x
        let empty = CaretOffset(primary: 0, secondary: 0)
        var table = [CaretOffset](repeating: empty, count: text.utf16.count + 1)
        var origins = [CGFloat](repeating: 0, count: units.count)
        var ends = [CGFloat](repeating: 0, count: units.count)
        for place in order {
            let unit = units[place]
            let forward = level[place] % 2 == 0
            origins[place] = x
            ends[place] = forward ? x + width(unit) : x
            for index in unit.start..<min(unit.end, table.count) {
                let offset = (index == unit.start) == forward ? x : x + width(unit)
                table[index] = CaretOffset(primary: offset, secondary: offset)
            }
            x += width(unit)
        }
        for place in units.indices.dropFirst() {
            table[units[place].start].secondary = ends[place - 1]
        }
        table[table.count - 1] = CaretOffset(primary: left, secondary: ends.last ?? left)
        let hanging = units.filter { $0.start >= trailing && $0.start < broken }
        if justified && !hanging.isEmpty {
            var edge: CGFloat = 0
            for unit in hanging {
                table[unit.start].primary = edge
                if unit.start > trailing { table[unit.start].secondary = edge }
                edge = natural(unit) / 2
            }
            for index in broken..<table.count { table[index] = empty }
            if broken == characters.count {
                let first = order.first { units[$0].start < trailing }
                let end = first.map { natural(units[$0]) / 2 } ?? 0
                table[table.count - 1] = CaretOffset(primary: end, secondary: end)
            }
        }
        // The same halfway edge stands behind a first character that is leftmost, before what hangs
        // at the left end of a justified line, or before the hard break of one without white space.
        let breaksBare = broken < characters.count && trailing == broken
        if (justified && !hanging.isEmpty || breaksBare) && units.count > 1 && units[1].start < trailing
            && level[0] % 2 == 0 && origins[0] == 0 {
            let before = hanging.last.map(natural) ?? 0
            let edge = justified ? units[0].trailing + (before - natural(units[0])) / 2 : units[0].trailing / 2
            table[units[1].start] = CaretOffset(primary: edge, secondary: edge)
        }
        return table
    }
}

/// The embedding level of each UTF-16 unit of a line in a right-to-left paragraph.
private func bidiLevels(_ text: String, member: String) -> [UInt8] {
    let units = Array(text.utf16)
    guard !units.isEmpty else { return [] }
    var status = U_ZERO_ERROR
    guard let bidi = swift_ubidi_openSized(Int32(units.count), 0, &status) else { nashiUnimplemented(member) }
    defer { swift_ubidi_close(bidi) }
    return units.withUnsafeBufferPointer { buffer in
        swift_ubidi_setPara(bidi, buffer.baseAddress!, Int32(units.count), 1, nil, &status)
        guard status.rawValue <= U_ZERO_ERROR.rawValue,
              let levels = swift_ubidi_getLevels(bidi, &status),
              status.rawValue <= U_ZERO_ERROR.rawValue else { nashiUnimplemented(member) }
        return Array(UnsafeBufferPointer(start: levels, count: units.count))
    }
}

/// How a line stands in a frame: its place, and the metrics and spacing around it.
internal struct FrameLine {
    let line: CTLine
    /// The line's x in the frame and the indent it starts from.
    var x: CGFloat
    var margin: CGFloat
    /// How far the baseline lies below the top of the line, and the next line's top below it.
    var ascent: CGFloat
    var descent: CGFloat
    var endsParagraph: Bool
    let style: HostParagraphStyle
}

extension CTTypesetter {
    /// The line of a frame of `width` that starts at `location`, which moves past it. `hang` is
    /// what the width may be exceeded by when a size is suggested. `rightToLeftScript` keeps what
    /// the lines of a paragraph have found out about its first script.
    internal func frameLine(_ location: inout Int, limit: Int, width: CGFloat, hang: CGFloat,
                            rightToLeftScript: inout Bool?, member: String) -> FrameLine {
        let start = location
        let style = paints[start].attributes.paragraph ?? HostParagraphStyle()
        validate(style, member: member)
        let startsParagraph = start == 0 || paragraphSeparators.contains(string.character(at: start - 1))
        let margin = startsParagraph ? style.firstLineHeadIndent : style.headIndent
        let right = style.tailIndent > 0 ? style.tailIndent : width + style.tailIndent
        let available = max(0, right - margin)
        let rightToLeft = style.baseWritingDirection == 1
        // The tail indent of a right-to-left paragraph is recorded from the trailing margin alone.
        guard !rightToLeft || style.tailIndent <= 0 else { nashiUnimplemented(member) }
        if startsParagraph { rightToLeftScript = nil }
        // Where the direction or the side follows the script, only left-to-right ones are recorded.
        if paints[start].attributes.paragraph != nil && (style.baseWritingDirection == -1
            || style.baseWritingDirection == 0 && (style.alignment == 3 || style.alignment == 4)) {
            let found = rightToLeftScript ?? startsRightToLeft(paragraphOf: start)
            rightToLeftScript = found
            guard !found else { nashiUnimplemented(member) }
        }

        var count: Int
        var line: CTLine
        switch style.lineBreakMode {
        case 0, 1:
            let cluster = style.lineBreakMode == 1
            count = breakCount(from: start, limit: limit, width: Double(available), cluster: cluster,
                               tabOrigin: margin, member: member)
            // A cluster break takes a CR and its LF one at a time; a line of a frame takes both.
            if cluster && start + count < limit && count > 0 && string.character(at: start + count - 1) == 0x0D
                && string.character(at: start + count) == 0x0A { count += 1 }
            if hang > 0 {
                let longer = breakCount(from: start, limit: limit, width: Double(available + hang),
                                        cluster: cluster, tabOrigin: margin, member: member)
                if longer > count, self.line(start..<start + longer, following: "", tabOrigin: margin,
                                             member: member).visibleWidth <= available {
                    count = longer
                }
            }
            line = self.line(start..<start + count, following: frameFollowing(start + count, limit: limit),
                             tabOrigin: margin, member: member)
        case 2...5:
            // Clipped and truncated paragraphs take one line each, whatever its width.
            count = lineCount(from: start, limit: limit)
            line = self.line(start..<start + count, following: "", tabOrigin: margin, member: member)
            if style.lineBreakMode > 2 && line.width > available {
                let types: [CTLineTruncationType] = [.start, .end, .middle]
                let token = CTLine(text: "\u{2026}", font: paints[start].attributes.font, paints: [paints[start]],
                                   location: 0, member: member)
                guard !rightToLeft, let truncated = CTLineCreateTruncatedLine(
                    line, Double(available), types[Int(style.lineBreakMode) - 3], token) else {
                    nashiUnimplemented(member)
                }
                line = truncated
            }
        default:
            nashiUnimplemented(member)
        }
        location += count
        let endsParagraph = count > 0 && paragraphSeparators.contains(string.character(at: location - 1))
        // An empty line of a frame keeps its place in the string.
        if count == 0 { line = line.moved(to: start) }

        var alignment = style.alignment
        guard alignment <= 4 else { nashiUnimplemented(member) }
        if alignment == 3 {
            alignment = 4
            if !endsParagraph && location < string.length && available > line.visibleWidth
                && width < .greatestFiniteMagnitude {
                line = justified(line, to: available, member: member)
                alignment = 0
                if rightToLeft { alignment = 1 }
            }
        }
        if alignment == 4 { alignment = rightToLeft ? 1 : 0 }
        // A right-to-left paragraph's room, as recorded, starts at the tail indent.
        let low = rightToLeft ? style.tailIndent : margin
        let high = rightToLeft ? style.tailIndent + available : right
        let visible = line.visibleWidth
        let x: CGFloat
        switch alignment {
        case 1: x = high - visible
        case 2: x = low + (high - low - visible) / 2
        default: x = low
        }
        line.placeRightToLeftCarets(member: member)

        // The multiple raises the line above its baseline; the limits then take from or give to
        // both sides of it.
        var ascent = line.layoutAscent.rounded()
        var descent = line.descent
        if style.lineHeightMultiple > 0 {
            ascent += (ascent + descent.rounded()) * (style.lineHeightMultiple - 1)
        }
        let height = ascent + descent.rounded()
        var limited = height
        if style.maximumLineHeight > 0 { limited = min(limited, style.maximumLineHeight) }
        if style.minimumLineHeight > 0 { limited = max(limited, style.minimumLineHeight) }
        if limited != height {
            let delta = limited - height
            ascent += (delta / 2).rounded(.down)
            descent = descent.rounded() + delta - (delta / 2).rounded(.down)
            line.limitedMetrics = (ascent, descent)
        }
        return FrameLine(line: line, x: x, margin: margin, ascent: ascent, descent: descent,
                         endsParagraph: endsParagraph, style: style)
    }

    private func frameFollowing(_ index: Int, limit: Int) -> String {
        index < limit ? composedCharacter(at: index).text : ""
    }

    private func justified(_ line: CTLine, to width: CGFloat, member: String) -> CTLine {
        guard let made = CTLineCreateJustifiedLine(line, 1, Double(width)) else { nashiUnimplemented(member) }
        guard let composition = made.composition else { return made }
        return CTLine(of: made, composition: composition, length: made.range.length, width: width, trailing: 0)
    }

    /// Whether the first strong character of the paragraph that holds `start` is right-to-left. It
    /// reads unit by unit, so framing stays linear in the text.
    private func startsRightToLeft(paragraphOf start: Int) -> Bool {
        var index = start
        while index > 0 && !paragraphSeparators.contains(string.character(at: index - 1)) { index -= 1 }
        while index < string.length {
            let unit = string.character(at: index)
            if paragraphSeparators.contains(unit) { break }
            index += 1
            var value = UChar32(unit)
            if UTF16.isLeadSurrogate(unit) && index < string.length
                && UTF16.isTrailSurrogate(string.character(at: index)) {
                value = 0x10000 + (value - 0xD800) << 10 + UChar32(string.character(at: index)) - 0xDC00
                index += 1
            }
            switch swift_u_charDirection(value) {
            case U_LEFT_TO_RIGHT: return false
            case U_RIGHT_TO_LEFT, U_RIGHT_TO_LEFT_ARABIC: return true
            default: continue
            }
        }
        return false
    }

    /// NaN values are read back as given; what layout makes of them is not recorded.
    private func validate(_ style: HostParagraphStyle, member: String) {
        let finite = [style.firstLineHeadIndent, style.headIndent, style.tailIndent, style.lineHeightMultiple,
                      style.minimumLineHeight, style.paragraphSpacing, style.paragraphSpacingBefore,
                      style.minimumLineSpacing, style.lineSpacingAdjustment]
        guard finite.allSatisfy(\.isFinite), !style.maximumLineHeight.isNaN, style.maximumLineSpacing >= 0,
              // Of the line bounds options, only these three are recorded.
              style.lineBoundsOptions & ~25 == 0 else { nashiUnimplemented(member) }
    }
}

extension FrameLine {
    /// The space below this line's descent before the next one: the rounded leading with the
    /// adjustment, held between the line spacing limits.
    var spacing: CGFloat {
        var spacing = line.leading.rounded() + style.lineSpacingAdjustment
        if style.minimumLineSpacing > 0 { spacing = max(spacing, style.minimumLineSpacing) }
        return min(spacing, style.maximumLineSpacing)
    }

    /// How far below this line's baseline the baseline of `next` lies.
    func distance(to next: FrameLine) -> CGFloat {
        var distance = descent.rounded() + spacing + next.ascent
        if endsParagraph { distance += max(0, style.paragraphSpacing) + max(0, next.style.paragraphSpacingBefore) }
        return distance
    }
}
