// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import _FoundationICU
internal import CNashiICULink
internal import NashiRuntime
internal import NashiFontBackend

public typealias CFOptionFlags = UInt

@frozen public struct CTLineBoundsOptions: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: CFOptionFlags

    public init(rawValue: CFOptionFlags) { self.rawValue = rawValue }

    public static var excludeTypographicLeading: CTLineBoundsOptions { .init(rawValue: 1) }
    public static var excludeTypographicShifts: CTLineBoundsOptions { .init(rawValue: 2) }
    public static var useHangingPunctuation: CTLineBoundsOptions { .init(rawValue: 4) }
    public static var useGlyphPathBounds: CTLineBoundsOptions { .init(rawValue: 8) }
    public static var useOpticalBounds: CTLineBoundsOptions { .init(rawValue: 16) }
    public static var includeLanguageExtents: CTLineBoundsOptions { .init(rawValue: 32) }
}

/// The caret offsets at a string index: before its character, and behind the one before it. They
/// differ where the text changes direction.
internal struct CaretOffset {
    var primary: CGFloat
    var secondary: CGFloat
}

/// A character of a line that a caret can stand before and behind: its string indexes, counted
/// from the line's start, and its two edges. CR and LF are two of them; a character that shaping
/// removes belongs to the one before it, and those at the line's start are one of their own.
internal struct CaretUnit {
    let start: Int
    var end: Int
    var isRemoved = false
    var leading: CGFloat = 0
    var trailing: CGFloat = 0
}

private func isRightToLeft(_ scalar: Unicode.Scalar) -> Bool {
    let direction = swift_u_charDirection(UChar32(scalar.value))
    return [U_RIGHT_TO_LEFT, U_RIGHT_TO_LEFT_ARABIC, U_RIGHT_TO_LEFT_EMBEDDING,
            U_RIGHT_TO_LEFT_OVERRIDE, U_RIGHT_TO_LEFT_ISOLATE].contains(direction)
}

internal extension CTLine {
    /// The line's glyphs as it shapes alone, without the kerning a wrapped line has with the next
    /// one, with clusters counted in the whole text of the line.
    func glyphs(member: String) -> [ShapedGlyph] {
        // No answer says where a font matrix puts carets or ink.
        guard let font else { return [] }
        guard font.hasIdentityMatrix else { nashiUnimplemented(member) }
        // Glyphs without their attributes stand for a line that none of them space or move.
        guard isPlain else { nashiUnimplemented(member) }
        // Nor what stands in a line for half a surrogate pair.
        guard !cuts else { nashiUnimplemented(member) }
        guard !text.unicodeScalars.contains(where: isRightToLeft) else { nashiUnimplemented(member) }
        var visible = ""
        var indexes: [Int] = []
        var index = 0
        var removed = 0
        for character in text {
            let length = character.utf16.count
            if !character.isLineSeparator {
                visible.append(character)
                if character.isRemovedByShaping {
                    removed += length
                } else {
                    // Shaping counts a glyph behind removed characters from the first of them.
                    for place in indexes.indices.suffix(removed) { indexes[place] = index }
                    removed = 0
                }
                indexes.append(contentsOf: index..<index + length)
            }
            index += length
        }
        return font.lineGlyphs(visible, style: paragraph, tabOrigin: tabOrigin, member: member).map {
            var glyph = $0
            glyph.cluster = indexes[$0.cluster]
            return glyph
        }
    }

    /// The glyphs as `glyphs(member:)` gives them, each with what its attributes add.
    func styledGlyphs(member: String) -> [LineGlyph] {
        guard let font else { return [] }
        // Tabs and half a surrogate pair take the stops and the refusal of the plain glyphs.
        if cuts || text.contains("\t") {
            return glyphs(member: member).map {
                LineGlyph(cluster: $0.cluster, glyph: $0.glyph, face: font.face, units: $0.advance,
                          scale: font.scale, spacing: 0, adjustment: $0.adjustment, offset: $0.offset)
            }
        }
        guard attributes.allSatisfy({ $0.font.hasIdentityMatrix }) else { nashiUnimplemented(member) }
        guard !text.unicodeScalars.contains(where: isRightToLeft) else { nashiUnimplemented(member) }
        return shapeLine(text, attributes, member: member)
    }

    /// The characters in visual order. Those that shaping joins into one glyph share its
    /// advance equally.
    func caretUnits(member: String) -> [CaretUnit] {
        // Carets of a right-to-left line are recorded by their offsets alone.
        guard rightToLeftOffsets == nil else { nashiUnimplemented(member) }
        return leftToRightCaretUnits(member: member)
    }

    func leftToRightCaretUnits(member: String) -> [CaretUnit] {
        if let composition { return composition.caretUnits(member: member) }
        var clusters: [Int: [LineGlyph]] = [:]
        for glyph in styledGlyphs(member: member) { clusters[glyph.cluster, default: []].append(glyph) }
        var groups: [[CaretUnit]] = []
        var index = 0
        func append(_ length: Int, separator: Bool, removed: Bool = false) {
            let unit = CaretUnit(start: index, end: index + length, isRemoved: removed)
            if removed, !groups.isEmpty {
                groups[groups.count - 1][groups[groups.count - 1].count - 1].end += length
            } else if separator || clusters[index] != nil || groups.isEmpty {
                // A separator has no glyph and never takes a share of the one before it.
                groups.append([unit])
            } else {
                groups[groups.count - 1].append(unit)
            }
            index += length
        }
        for character in text {
            if character == "\r\n" {
                append(1, separator: true)
                append(1, separator: true)
            } else {
                append(character.utf16.count, separator: character.isLineSeparator,
                       removed: character.isRemovedByShaping)
            }
        }
        var units: [CaretUnit] = []
        var pen = Pen()
        var x: CGFloat = 0
        for (number, group) in groups.enumerated() {
            let glyphs = (group[0].start..<group[group.count - 1].end).flatMap { clusters[$0] ?? [] }
            for glyph in glyphs { pen.advance(glyph) }
            // Inside the line the caret between two glyphs stands in the middle of what pair
            // kerning, kern and tracking put between them; behind the last it leaves out what kern
            // and tracking add. A separator's advance is all its own.
            let last = glyphs.last.flatMap { $0.face == nil ? nil : $0.spacing } ?? 0
            // What follows a mark, which has no advance, stays behind the caret.
            let shared = glyphs.last?.units == 0 ? 0 : last
            let between = glyphs.reduce(0) { $0 + $1.adjustment * $1.scale } + shared
            let start = x
            let width = pen.x - (number == groups.count - 1 ? last : between / 2) - start
            for (place, var unit) in group.enumerated() {
                unit.leading = x
                x = start + width * CGFloat(place + 1) / CGFloat(group.count)
                unit.trailing = x
                units.append(unit)
            }
        }
        return units
    }

    /// The union of the glyphs' ink. An empty box counts only until a later glyph replaces it.
    func glyphPathBounds(of kept: (Int) -> Bool, member: String) -> CGRect {
        guard paragraph?.baseWritingDirection != 1 else { nashiUnimplemented(member) }
        var boxes: [CGRect] = []
        if let composition {
            boxes = composition.inkBoxes(member: member)
        } else {
            var pen = Pen()
            for glyph in styledGlyphs(member: member) {
                let x = pen.x
                pen.advance(glyph)
                guard let face = glyph.face, kept(glyph.cluster) else { continue }
                let ink = face.inkBox(glyph.glyph, member: member)
                boxes.append(CGRect(x: x + (ink.x + glyph.offset.x) * glyph.scale,
                                    y: (ink.y + glyph.offset.y) * glyph.scale
                                        + attributes[glyph.cluster].baselineOffset,
                                    width: ink.width * glyph.scale, height: ink.height * glyph.scale))
            }
        }
        var bounds: CGRect?
        for box in boxes {
            if let union = bounds, !union.isEmpty {
                if !box.isEmpty { bounds = union.union(box) }
            } else {
                bounds = box
            }
        }
        return bounds ?? .zero
    }

    /// What hangs: the marks at the start end before the string index `leading`; the marks at the
    /// end, and the white space behind them or alone there, begin at `trailing`.
    func hangingMarks(member: String) -> (leading: Int, trailing: Int) {
        func hangs(_ character: Character, atEnd: Bool) -> Bool {
            guard isHangingCandidate(character) else { return false }
            guard let recorded = hangingPunctuation[character] else { nashiUnimplemented(member) }
            return atEnd ? recorded.trailing : recorded.leading
        }
        var leading = 0
        for character in text {
            guard hangs(character, atEnd: false) else { break }
            leading += character.utf16.count
        }
        var index = text.utf16.count
        var trailing = index
        var marked = false
        for character in text.reversed() {
            index -= character.utf16.count
            if marked || !character.isWhitespace {
                guard hangs(character, atEnd: true) else { break }
                marked = true
            }
            trailing = index
        }
        return (leading, trailing)
    }
}

/// Whether the character belongs to a class the option's documentation names.
private func isHangingCandidate(_ character: Character) -> Bool {
    let scalar = character.unicodeScalars.first!
    let periodsCommasAsterisks: Set<Unicode.Scalar> = [
        ".", ",", "*", "\u{3001}", "\u{3002}", "\u{FE50}", "\u{FE51}", "\u{FE52}",
        "\u{FF0A}", "\u{FF0C}", "\u{FF0E}", "\u{FF61}", "\u{FF64}",
    ]
    return periodsCommasAsterisks.contains(scalar) || scalar.properties.isDash || scalar.properties.isQuotationMark
}

/// Which marks hang at the start and at the end of a line, as recorded.
private let hangingPunctuation: [Character: (leading: Bool, trailing: Bool)] = {
    var marks: [Character: (leading: Bool, trailing: Bool)] = [:]
    for mark in "\"'\u{2018}\u{2019}\u{201C}\u{AB}\u{BB}\u{2039}\u{203A}" { marks[mark] = (true, true) }
    for mark in ".,-\u{2010}\u{201D}" { marks[mark] = (false, true) }
    for mark in "\u{201A}\u{201B}\u{201E}\u{201F}" { marks[mark] = (true, false) }
    for mark in "*\u{2012}\u{2013}\u{2014}\u{2015}\u{3001}\u{3002}\u{300C}\u{300D}\u{300E}\u{300F}\u{301D}\u{301F}"
        + "\u{FF02}\u{FF07}\u{FF0A}\u{FF0C}\u{FF0D}\u{FF0E}\u{FF61}\u{FF64}" {
        marks[mark] = (false, false)
    }
    return marks
}()

/// The margins language extents add, per point of size: at the left, at the right, below the
/// descent and above the ascent. They are recorded for upright faces of two weights.
private func languageMargins(_ face: FontFace, member: String) -> (CGFloat, CGFloat, CGFloat, CGFloat) {
    guard !face.isSlanted else { nashiUnimplemented(member) }
    switch face.weight {
    case 400: return (0.186524, 0.112001, 0.25179, 0.157228)
    case 700: return (0.204753, 0.143001, 0.26579, 0.157228)
    default: nashiUnimplemented(member)
    }
}

public func CTLineGetOffsetForStringIndex(
    _ line: CTLine, _ charIndex: CFIndex, _ secondaryOffset: UnsafeMutablePointer<CGFloat>?
) -> CGFloat {
    let member = "CTLineGetOffsetForStringIndex(_:_:_:)"
    guard !line.cuts else { nashiUnimplemented(member) }
    // Glyph path bounds in the paragraph style move every offset by the first glyph's side bearing.
    let shift = line.glyphPathShift(member: member)
    let table = line.rightToLeftOffsets
        ?? line.backwardTabOffsets(member: member)?.map { CaretOffset(primary: $0, secondary: $0) }
    if let table {
        let index = max(0, min(charIndex - line.range.location, table.count - 1))
        secondaryOffset?.pointee = table[index].secondary - shift
        return table[index].primary - shift
    }
    var offset: CGFloat = 0
    if let split = line.composition?.splitOffset, charIndex - line.range.location == split.index {
        secondaryOffset?.pointee = split.secondary
        return split.primary
    }
    if charIndex > line.range.location {
        let units = line.caretUnits(member: member)
        let index = charIndex - line.range.location
        if line.composition?.unknownOffsets?.contains(index) == true {
            nashiUnimplemented("CTLineGetOffsetForStringIndex(_:_:_:)")
        }
        // A line cut without its beginning has no caret for the indexes before the kept ones.
        if line.composition?.zeroOffsets?.contains(index) == true
            || line.composition != nil && units.allSatisfy({ index < $0.start }) {
            offset = 0
        } else if let unit = units.first(where: { index < $0.end }) {
            offset = index == unit.start ? unit.leading : unit.trailing
        } else {
            offset = units.last?.trailing ?? 0
        }
    }
    secondaryOffset?.pointee = offset - shift
    return offset - shift
}

public func CTLineGetStringIndexForPosition(_ line: CTLine, _ position: CGPoint) -> CFIndex {
    let units = line.caretUnits(member: "CTLineGetStringIndexForPosition(_:_:)")
    // The empty line answers the value of kCFNotFound.
    guard !units.isEmpty else { return -1 }
    // Removed characters at the start answer with what is behind them, if anything is. A NaN x
    // passes every middle.
    let answering = units.count > 1 && units[0].isRemoved ? units.dropFirst() : units[...]
    let passed = answering.prefix { !(position.x < ($0.leading + $0.trailing) / 2) }
    return line.range.location + (passed.last?.end ?? 0)
}

public func CTLineEnumerateCaretOffsets(
    _ line: CTLine, _ block: @escaping (Double, CFIndex, Bool, UnsafeMutablePointer<Bool>) -> Void
) {
    var units = line.caretUnits(member: "CTLineEnumerateCaretOffsets(_:_:)")
    // The empty line has one caret pair, whose trailing index is the one before its location.
    if units.isEmpty { units = [CaretUnit(start: 0, end: 0)] }
    var calls = units.flatMap {
        [(x: $0.leading, index: $0.start, isLeading: true), (x: $0.trailing, index: $0.end - 1, isLeading: false)]
    }
    // A composed line's edges are called from left to right, which a character squeezed to less
    // than no width makes differ from the characters' order.
    if line.composition != nil && !calls.contains(where: { $0.x.isNaN }) {
        calls = calls.enumerated().sorted {
            ($0.element.x, $0.offset) < ($1.element.x, $1.offset)
        }.map(\.element)
    }
    var stop = false
    for call in calls {
        withUnsafeMutablePointer(to: &stop) {
            block(Double(call.x), line.range.location + call.index, call.isLeading, $0)
        }
        if stop { return }
    }
}

public func CTLineGetBoundsWithOptions(_ line: CTLine, _ options: CTLineBoundsOptions) -> CGRect {
    let member = "CTLineGetBoundsWithOptions(_:_:)"
    guard let font = line.font else { return .zero }
    // Nor what it makes of any of the options' bounds.
    guard font.hasIdentityMatrix, line.attributes.allSatisfy({ $0.font.hasIdentityMatrix }) else {
        nashiUnimplemented(member)
    }
    // Hanging punctuation and language extents of a truncated or justified line are not recorded.
    if line.composition != nil && !options.isDisjoint(with: [.useHangingPunctuation, .includeLanguageExtents]) {
        nashiUnimplemented(member)
    }
    let hanging = options.contains(.useHangingPunctuation)
        ? line.hangingMarks(member: "CTLineGetBoundsWithOptions.useHangingPunctuation")
        : (leading: 0, trailing: line.range.length)
    // The fonts have no optical bounds of their own, so optical bounds are typographic ones.
    if options.contains(.useGlyphPathBounds) && !options.contains(.useOpticalBounds) {
        return line.glyphPathBounds(of: { $0 >= hanging.leading && $0 < hanging.trailing }, member: member)
    }
    var x: CGFloat = 0
    var width = line.width
    if options.contains(.useHangingPunctuation) {
        guard line.paragraph?.baseWritingDirection != 1 else { nashiUnimplemented(member) }
        let glyphs = line.styledGlyphs(member: member)
        func advance(_ hangs: (Int) -> Bool) -> CGFloat {
            penWidth(glyphs.filter { hangs($0.cluster) })
        }
        x = advance { $0 < hanging.leading }
        // A mark that is the whole line hangs at both ends and is taken off twice.
        width -= x + advance { $0 >= hanging.trailing }
    }
    // Baseline offsets move the glyphs' ink and not these bounds.
    let fonts = line.unshiftedFonts
    let ascent = fonts.map(CTFontGetAscent).max() ?? 0
    let descent = fonts.map(CTFontGetDescent).max() ?? 0
    let leading = options.contains(.excludeTypographicLeading) ? 0 : fonts.map(CTFontGetLeading).max() ?? 0
    var bounds = CGRect(x: x, y: -(descent + leading), width: width,
                        height: ascent + descent + leading)
    if options.contains(.includeLanguageExtents) {
        // The leading is not counted. The margins are recorded for a line of one font.
        guard line.attributes.allSatisfy({ $0.font == font }) else { nashiUnimplemented(member) }
        let (left, right, below, above) = languageMargins(font.face,
            member: "CTLineGetBoundsWithOptions.includeLanguageExtents")
        bounds = CGRect(x: x - left * font.size, y: -descent - below * font.size,
                        width: width + (left + right) * font.size,
                        height: ascent + descent + (below + above) * font.size)
    }
    return bounds
}

public func CTLineGetPenOffsetForFlush(_ line: CTLine, _ flushFactor: CGFloat, _ flushWidth: Double) -> Double {
    line.requireExtent("CTLineGetPenOffsetForFlush(_:_:_:)")
    // A NaN factor or width stays NaN, except beside a width of zero or less.
    guard !(flushWidth <= 0) else { return 0 }
    let factor = flushFactor.isNaN ? flushFactor : min(max(flushFactor, 0), 1)
    return Double(factor) * (flushWidth - Double(line.visibleWidth))
}
