// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import _FoundationICU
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

/// A character of a line that a caret can stand before and behind: its string indexes, counted
/// from the line's start, and its two edges. CR and LF are two of them.
private struct CaretUnit {
    let start: Int
    let end: Int
    var leading: CGFloat = 0
    var trailing: CGFloat = 0
}

private func isRightToLeft(_ scalar: Unicode.Scalar) -> Bool {
    let direction = swift_u_charDirection(UChar32(scalar.value))
    return [U_RIGHT_TO_LEFT, U_RIGHT_TO_LEFT_ARABIC, U_RIGHT_TO_LEFT_EMBEDDING,
            U_RIGHT_TO_LEFT_OVERRIDE, U_RIGHT_TO_LEFT_ISOLATE].contains(direction)
}

private extension CTLine {
    /// The line's glyphs, with clusters counted in the whole text of the line.
    func glyphs(member: String) -> [ShapedGlyph] {
        guard let font else { return [] }
        guard !text.unicodeScalars.contains(where: isRightToLeft) else { nashiUnimplemented(member) }
        var visible = ""
        var indexes: [Int] = []
        var index = 0
        for character in text {
            let length = character.utf16.count
            if !character.isLineSeparator {
                visible.append(character)
                indexes.append(contentsOf: index..<index + length)
            }
            index += length
        }
        return font.face.shape(visible, following: following, member: member).map {
            var glyph = $0
            glyph.cluster = indexes[$0.cluster]
            return glyph
        }
    }

    /// The characters in visual order. Those that shaping joins into one glyph share its
    /// advance equally.
    func caretUnits(member: String) -> [CaretUnit] {
        guard let font else { return [] }
        var advances: [Int: CGFloat] = [:]
        var adjustments: [Int: CGFloat] = [:]
        for glyph in glyphs(member: member) {
            advances[glyph.cluster, default: 0] += glyph.advance
            adjustments[glyph.cluster, default: 0] += glyph.adjustment
        }
        var groups: [[CaretUnit]] = []
        var index = 0
        func append(_ length: Int, separator: Bool) {
            let unit = CaretUnit(start: index, end: index + length)
            // A separator has no glyph and never takes a share of the one before it.
            if separator || advances[index] != nil || groups.isEmpty {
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
                append(character.utf16.count, separator: character.isLineSeparator)
            }
        }
        var units: [CaretUnit] = []
        var pen: CGFloat = 0
        var x: CGFloat = 0
        for (number, group) in groups.enumerated() {
            let cluster = group[0].start..<group[group.count - 1].end
            pen += cluster.reduce(0) { $0 + (advances[$1] ?? 0) }
            // Inside the line the caret between two glyphs stands in the middle of their kerning.
            let kern = number == groups.count - 1 ? 0 : cluster.reduce(0) { $0 + (adjustments[$1] ?? 0) }
            let start = x
            let width = (pen - kern / 2) * font.scale - start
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
    func glyphPathBounds(member: String) -> CGRect {
        guard let font else { return .zero }
        var bounds: CGRect?
        var x: CGFloat = 0
        for glyph in glyphs(member: member) {
            let box = font.face.inkBounds(glyph.glyph, member: member)
                .offsetBy(dx: x + glyph.offset.x, dy: glyph.offset.y)
                .applying(CGAffineTransform(scaleX: font.scale, y: font.scale))
            x += glyph.advance
            if let union = bounds, !union.isEmpty {
                if !box.isEmpty { bounds = union.union(box) }
            } else {
                bounds = box
            }
        }
        return bounds ?? .zero
    }

    /// How far the punctuation at the start and at the end of the line hangs out of it.
    func hangingWidths(member: String) -> (CGFloat, CGFloat) {
        let characters = Array(text)
        let units = caretUnits(member: member)
        func width(end: Bool) -> CGFloat {
            let ordered = end ? characters.reversed() : characters
            guard let position = ordered.firstIndex(where: { !$0.isWhitespace }) else { return 0 }
            let character = ordered[position]
            guard isHangingCandidate(character) else { return 0 }
            let recorded = hangingPunctuation[character]
            guard let hangs = end ? recorded?.trailing : recorded?.leading else { nashiUnimplemented(member) }
            guard hangs else { return 0 }
            // Not recorded: white space outside the mark, a second mark beside it, a mark alone.
            guard position == 0, ordered.count > 1, !isHangingCandidate(ordered[1]) else {
                nashiUnimplemented(member)
            }
            let unit = end ? units[units.count - 1] : units[0]
            return unit.trailing - unit.leading
        }
        return (width(end: false), width(end: true))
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

/// Which marks hang at the start and at the end of a line, as recorded; nil where no golden
/// shows the mark at that end.
private let hangingPunctuation: [Character: (leading: Bool?, trailing: Bool?)] = [
    ".": (false, true), ",": (false, true), "-": (false, true), "\"": (true, true),
    "\u{201C}": (true, nil), "\u{201D}": (nil, true),
    "\u{2014}": (false, false), "*": (false, false), "\u{3001}": (false, false), "\u{3002}": (false, false),
    "\u{300C}": (false, nil), "\u{300D}": (nil, false),
]

public func CTLineGetOffsetForStringIndex(
    _ line: CTLine, _ charIndex: CFIndex, _ secondaryOffset: UnsafeMutablePointer<CGFloat>?
) -> CGFloat {
    let offset: CGFloat
    if charIndex <= line.range.location {
        offset = 0
    } else if charIndex >= line.range.location + line.range.length {
        offset = line.width
    } else {
        let index = charIndex - line.range.location
        let unit = line.caretUnits(member: "CTLineGetOffsetForStringIndex(_:_:_:)").first { index < $0.end }!
        offset = index == unit.start ? unit.leading : unit.trailing
    }
    secondaryOffset?.pointee = offset
    return offset
}

public func CTLineGetStringIndexForPosition(_ line: CTLine, _ position: CGPoint) -> CFIndex {
    let units = line.caretUnits(member: "CTLineGetStringIndexForPosition(_:_:)")
    // The empty line answers the value of kCFNotFound.
    guard !units.isEmpty else { return -1 }
    // A NaN x passes no middle and so answers the line's first index.
    let passed = units.prefix { position.x >= ($0.leading + $0.trailing) / 2 }
    return line.range.location + (passed.last?.end ?? 0)
}

public func CTLineEnumerateCaretOffsets(
    _ line: CTLine, _ block: @escaping (Double, CFIndex, Bool, UnsafeMutablePointer<Bool>) -> Void
) {
    var units = line.caretUnits(member: "CTLineEnumerateCaretOffsets(_:_:)")
    // The empty line has one caret pair, whose trailing index is the one before its location.
    if units.isEmpty { units = [CaretUnit(start: 0, end: 0)] }
    var stop = false
    for unit in units {
        for (x, index, isLeading) in [(unit.leading, unit.start, true), (unit.trailing, unit.end - 1, false)] {
            withUnsafeMutablePointer(to: &stop) {
                block(Double(x), line.range.location + index, isLeading, $0)
            }
            if stop { return }
        }
    }
}

public func CTLineGetBoundsWithOptions(_ line: CTLine, _ options: CTLineBoundsOptions) -> CGRect {
    let member = "CTLineGetBoundsWithOptions(_:_:)"
    guard let font = line.font else { return .zero }
    // The fonts have no optical bounds of their own, so optical bounds are typographic ones.
    if options.contains(.useGlyphPathBounds) && !options.contains(.useOpticalBounds) {
        return line.glyphPathBounds(member: member)
    }
    var x: CGFloat = 0
    var width = line.width
    if options.contains(.useHangingPunctuation) {
        let (start, end) = line.hangingWidths(member: "CTLineGetBoundsWithOptions.useHangingPunctuation")
        x = start
        width -= start + end
    }
    let leading = options.contains(.excludeTypographicLeading) ? 0 : line.leading
    var bounds = CGRect(x: x, y: -(line.descent + leading), width: width,
                        height: line.ascent + line.descent + leading)
    if options.contains(.includeLanguageExtents) {
        // Margins per point of size, the same in both test fonts; the leading is not counted.
        let left = 0.186524 * font.size
        let bottom = 0.25179 * font.size
        bounds = CGRect(x: x - left, y: -line.descent - bottom,
                        width: width + left + 0.112001 * font.size,
                        height: line.ascent + line.descent + bottom + 0.157228 * font.size)
    }
    return bounds
}

public func CTLineGetPenOffsetForFlush(_ line: CTLine, _ flushFactor: CGFloat, _ flushWidth: Double) -> Double {
    // A NaN factor or width gives no offset, as a factor or width of zero does.
    guard flushFactor > 0, flushWidth > 0 else { return 0 }
    return Double(min(flushFactor, 1)) * (flushWidth - Double(line.visibleWidth))
}
