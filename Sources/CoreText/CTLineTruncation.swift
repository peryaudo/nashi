// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

@frozen public struct CTLineTruncationType: RawRepresentable, Hashable, Sendable, BitwiseCopyable {
    public let rawValue: UInt32

    public init?(rawValue: UInt32) { self.rawValue = rawValue }
    private init(_ value: UInt32) { rawValue = value }

    public static var start: CTLineTruncationType { .init(0) }
    public static var end: CTLineTruncationType { .init(1) }
    public static var middle: CTLineTruncationType { .init(2) }
}

/// One character's place in a composed line: its string indexes from the line's start, the width
/// its glyph has in the font and how far it moves the pen.
internal struct LinePiece {
    var start: Int
    var end: Int
    var natural: CGFloat
    var advance: CGFloat
}

/// The characters one glyph cluster draws. They are kept or cut together.
internal struct LineGroup {
    enum Kind {
        case space, noBreakSpace, ideographicSpace, newline, otherBlank, ordinary

        var isBlank: Bool { self != .ordinary }
        var isSpace: Bool { self == .space || self == .noBreakSpace }
    }

    var pieces: [LinePiece]
    /// The glyphs, each with its x from the group's origin.
    var glyphs: [(glyph: ShapedGlyph, font: CTFont, x: CGFloat)]
    var glyphCount: Int
    var kind: Kind

    var advance: CGFloat { pieces.reduce(0) { $0 + $1.advance } }
}

/// The groups of a truncated or justified line, in logical order.
internal final class LineComposition {
    let groups: [LineGroup]
    /// The caret pieces where they differ from the groups' own.
    var carets: [LinePiece]?
    /// String indexes, from the line's start, whose offset is not recorded.
    var unknownOffsets: Range<Int>?
    /// String indexes, from the line's start, whose offset is 0.
    var zeroOffsets: Range<Int>?
    /// A token with more characters than it replaces has no recorded string indexes.
    var hasUnknownIndexes = false

    init(_ groups: [LineGroup]) { self.groups = groups }

    var glyphCount: Int { groups.reduce(0) { $0 + $1.glyphCount } }
    var fonts: [CTFont] { groups.flatMap { $0.glyphs.map(\.font) } }

    /// The carets stand in visual order. Between two neighbours the edge is halfway from where the
    /// first glyph's own width ends to where the second begins.
    func caretUnits(member: String) -> [CaretUnit] {
        guard !hasUnknownIndexes else { nashiUnimplemented(member) }
        var origin: CGFloat = 0
        var placed: [(piece: LinePiece, origin: CGFloat)] = []
        for piece in carets ?? groups.flatMap(\.pieces) {
            placed.append((piece, origin))
            origin += piece.advance
        }
        if !placed.contains(where: { $0.origin.isNaN }) {
            placed = placed.enumerated().sorted {
                ($0.element.origin, $0.offset) < ($1.element.origin, $1.offset)
            }.map(\.element)
        }
        var units = placed.map {
            CaretUnit(start: $0.piece.start, end: $0.piece.end,
                      leading: $0.origin, trailing: $0.origin + $0.piece.natural)
        }
        for index in units.indices.dropLast() {
            let edge = (units[index].trailing + units[index + 1].leading) / 2
            units[index].trailing = edge
            units[index + 1].leading = edge
        }
        return units
    }

    func inkBoxes(member: String) -> [CGRect] {
        var boxes: [CGRect] = []
        var origin: CGFloat = 0
        for group in groups {
            for (glyph, font, x) in group.glyphs {
                let ink = font.face.inkBox(glyph.glyph, member: member)
                var box = CGRect(x: (ink.x + glyph.offset.x) * font.scale + origin + x,
                                 y: (ink.y + glyph.offset.y) * font.scale,
                                 width: ink.width * font.scale, height: ink.height * font.scale)
                // A glyph without a finite position adds only its height, as recorded.
                if !box.origin.x.isFinite, let first = boxes.first {
                    box.origin.x = first.origin.x
                    box.size.width = first.width
                }
                boxes.append(box)
            }
            origin += group.advance
        }
        return boxes
    }
}

private func kind(of character: Character) -> LineGroup.Kind {
    switch character {
    case " ": return .space
    case "\u{A0}": return .noBreakSpace
    case "\u{3000}": return .ideographicSpace
    default:
        if character.isLineSeparator { return .newline }
        return character.isWhitespace ? .otherBlank : .ordinary
    }
}

private extension CTLine {
    func groups(member: String) -> [LineGroup] {
        if let composition {
            guard composition.carets == nil, composition.unknownOffsets == nil,
                  !composition.hasUnknownIndexes else { nashiUnimplemented(member) }
            return composition.groups
        }
        guard let font else { return [] }
        let shaped = Dictionary(grouping: glyphs(member: member), by: \.cluster)
        var groups: [LineGroup] = []
        var index = 0
        for character in text {
            // CR and LF are two characters to the carets.
            let parts: [(Int, LineGroup.Kind)] = character == "\r\n"
                ? [(1, .newline), (1, .newline)] : [(character.utf16.count, kind(of: character))]
            for (length, kind) in parts {
                let piece = LinePiece(start: index, end: index + length, natural: 0, advance: 0)
                if kind == .newline {
                    groups.append(LineGroup(pieces: [piece], glyphs: [], glyphCount: 1, kind: kind))
                } else if let own = shaped[index] {
                    var x: CGFloat = 0
                    var placed: [(glyph: ShapedGlyph, font: CTFont, x: CGFloat)] = []
                    for glyph in own {
                        placed.append((glyph, font, x))
                        x += glyph.advance * font.scale
                    }
                    var first = piece
                    first.advance = x
                    first.natural = own.reduce(0) { $0 + $1.advance - $1.adjustment } * font.scale
                    groups.append(LineGroup(pieces: [first], glyphs: placed, glyphCount: own.count, kind: kind))
                } else if character.isRemovedByShaping {
                    guard !groups.isEmpty else { nashiUnimplemented(member) }
                    groups[groups.count - 1].pieces[groups[groups.count - 1].pieces.count - 1].end += length
                } else {
                    // A character joined into the glyph before it shares that glyph's widths.
                    guard let last = groups.indices.last, !groups[last].glyphs.isEmpty else {
                        nashiUnimplemented(member)
                    }
                    groups[last].pieces.append(piece)
                    let count = CGFloat(groups[last].pieces.count)
                    let natural = groups[last].pieces.reduce(0) { $0 + $1.natural } / count
                    let advance = groups[last].advance / count
                    for place in groups[last].pieces.indices {
                        groups[last].pieces[place].natural = natural
                        groups[last].pieces[place].advance = advance
                    }
                }
                index += length
            }
        }
        return groups
    }
}

/// How many of the groups, taken in order, fit in `room`.
private func fitting(_ groups: some Sequence<LineGroup>, _ room: CGFloat) -> Int {
    var width: CGFloat = 0
    var count = 0
    for group in groups {
        width += group.advance
        guard width <= room else { break }
        count += 1
    }
    return count
}

private func composed(_ source: CTLine, _ composition: LineComposition, length: Int) -> CTLine {
    let width = composition.groups.reduce(0) { $0 + $1.advance }
    let trailing = composition.groups.reversed().prefix { $0.kind.isBlank }.reduce(0) { $0 + $1.advance }
    return CTLine(of: source, composition: composition, length: length, width: width, trailing: trailing)
}

public func CTLineCreateTruncatedLine(
    _ line: CTLine, _ width: Double, _ truncationType: CTLineTruncationType, _ truncationToken: CTLine?
) -> CTLine? {
    let member = "CTLineCreateTruncatedLine(_:_:_:_:)"
    let tokenWidth = truncationToken?.width ?? 0
    let width = CGFloat(width)
    // A NaN width fails too.
    guard width >= 0, !(tokenWidth > width) else { return nil }
    if line.width <= width { return line }
    guard [.start, .end, .middle].contains(truncationType) else { nashiUnimplemented(member) }
    let groups = line.groups(member: member)
    let length = line.range.length
    // Only the trailing white space overflows: the line loses it and gets no token.
    if line.visibleWidth <= width {
        let kept = Array(groups.reversed().drop { $0.kind.isBlank }.reversed())
        let composition = LineComposition(kept)
        let removedFrom = (kept.last?.pieces.last?.end ?? 0) + 1
        composition.unknownOffsets = removedFrom..<max(length, removedFrom)
        return composed(line, composition, length: length)
    }
    let trailing = line.width - line.visibleWidth
    let token = truncationToken?.groups(member: member) ?? []
    let hasToken = token.contains { $0.glyphCount > 0 }

    var head: [LineGroup] = []
    var tail: [LineGroup] = []
    /// Where the removed range begins and ends, from the line's start.
    var removedStart = 0
    var removedEnd = length
    var newLength = length
    // A glyph cut off before the kept end leaves its later characters behind, without width.
    var leftover: LineGroup?

    func cutBeforeTail(_ keptFrom: Int, trimmed: Bool) {
        removedEnd = tail.first?.pieces.first?.start ?? length
        let last = groups[keptFrom - 1]
        guard !tail.isEmpty, !trimmed, last.pieces.count > 1 else { return }
        guard hasToken else { nashiUnimplemented(member) }
        removedEnd = last.pieces[0].end
        let rest = last.pieces.dropFirst().map { LinePiece(start: $0.start, end: $0.end, natural: 0, advance: 0) }
        leftover = LineGroup(pieces: rest, glyphs: [], glyphCount: 0, kind: .ordinary)
    }

    switch truncationType {
    case .end:
        let count = fitting(groups, width - tokenWidth + trailing)
        head = Array(groups.prefix(count))
        let keptEnd = head.last?.pieces.last?.end ?? 0
        while head.last?.kind == .space { head.removeLast() }
        removedStart = head.last?.pieces.last?.end ?? 0
        if head.last?.kind.isBlank == true || (!hasToken && removedStart != keptEnd) {
            nashiUnimplemented(member)
        }
        removedEnd = removedStart + length - keptEnd
        newLength = removedEnd
    case .start:
        guard trailing == 0 else { nashiUnimplemented(member) }
        let count = fitting(groups.reversed(), width - tokenWidth)
        tail = Array(groups.suffix(count))
        var trimmed = false
        while tail.first?.kind == .space {
            tail.removeFirst()
            trimmed = true
        }
        if tail.first?.kind.isBlank == true || (!hasToken && trimmed) { nashiUnimplemented(member) }
        cutBeforeTail(groups.count - tail.count, trimmed: trimmed)
    default:
        guard trailing == 0 else { nashiUnimplemented(member) }
        let half = (width - tokenWidth) / 2
        head = Array(groups.prefix(fitting(groups, half)))
        tail = Array(groups.suffix(fitting(groups.reversed(), half)))
        if head.last?.kind.isBlank == true || tail.first?.kind.isBlank == true { nashiUnimplemented(member) }
        removedStart = head.last?.pieces.last?.end ?? 0
        cutBeforeTail(groups.count - tail.count, trimmed: false)
    }

    var inserted: [LineGroup] = []
    let composition: LineComposition
    if hasToken {
        var unknown = false
        inserted = token.map { group in
            var group = group
            for place in group.pieces.indices {
                group.pieces[place].start += removedStart
                group.pieces[place].end += removedStart
                unknown = unknown || group.pieces[place].start >= removedEnd
            }
            return group
        }
        let last = inserted.count - 1
        inserted[last].pieces[inserted[last].pieces.count - 1].end = removedEnd
        composition = LineComposition(head + inserted + (leftover.map { [$0] } ?? []) + tail)
        composition.hasUnknownIndexes = unknown
        if truncationType == .end {
            let start = inserted[last].pieces[inserted[last].pieces.count - 1].start
            composition.zeroOffsets = start + 1..<max(removedEnd, start + 1)
        }
    } else {
        // Without a token a line that keeps nothing is no line.
        if head.isEmpty && tail.isEmpty { return nil }
        if truncationType == .start {
            composition = LineComposition(tail)
            // The carets as recorded: the first glyph's width is shared among all the kept
            // characters, and the last of them takes the rest of the line.
            let pieces = tail.flatMap(\.pieces)
            guard pieces.count == tail.count, pieces.allSatisfy({ $0.natural == $0.advance && $0.end == $0.start + 1 })
            else { nashiUnimplemented(member) }
            let share = pieces[0].natural / CGFloat(pieces.count)
            let total = pieces.reduce(0) { $0 + $1.advance }
            composition.carets = pieces.enumerated().map { place, piece in
                let width = place == pieces.count - 1 ? total - share * CGFloat(place) : share
                return LinePiece(start: piece.start, end: piece.end, natural: width, advance: width)
            }
            composition.unknownOffsets = 0..<length + 1
        } else {
            guard !head.isEmpty else { nashiUnimplemented(member) }
            let last = head.count - 1
            let piece = head[last].pieces.count - 1
            let start = head[last].pieces[piece].start
            head[last].pieces[piece].end = removedEnd
            composition = LineComposition(head + tail)
            composition.unknownOffsets = start + 1..<max(removedEnd, start + 1)
        }
    }
    return composed(line, composition, length: newLength)
}

/// What each kind of gap gets of the room to add, which is negative to squeeze: a letter before a
/// letter, a space before a letter and a space before a space. The sizes are per point of the font.
private func shares(
    _ room: CGFloat, size: CGFloat, letters: Int, spaces: Int, doubled: Int, member: String
) -> (letter: CGFloat, space: CGFloat, double: CGFloat)? {
    let wordSpaces = CGFloat(spaces), letterCount = CGFloat(letters)
    if room > 0 {
        let quantum = size / 2, limit = size * 37 / 128
        if spaces + doubled == 0 { return (room / letterCount, 0, 0) }
        let base = (wordSpaces + 2 * CGFloat(doubled)) * quantum
        if room < base || letters == 0 {
            guard doubled == 0 else { nashiUnimplemented(member) }
            return (0, room / wordSpaces, 0)
        }
        let letter = min((room - base) / (letterCount + wordSpaces / 2), limit)
        if letter < limit { return (letter, quantum + letter / 2, 2 * quantum) }
        let space = quantum + limit / 2
        let excess = (room - letterCount * limit - wordSpaces * space - CGFloat(doubled) * 2 * quantum)
            / (wordSpaces + 2 * CGFloat(doubled))
        return (limit, space + excess, 2 * quantum + 2 * excess)
    }
    let quantum = size * 11 / 256, limit = size * 11 / 128
    guard doubled == 0 else { nashiUnimplemented(member) }
    if spaces == 0 {
        // Letters alone give no more than their limit.
        if -room > letterCount * limit { return nil }
        nashiUnimplemented(member)
    }
    if -room <= wordSpaces * quantum || letters == 0 { return (0, room / wordSpaces, 0) }
    let letter = min((-room - wordSpaces * quantum) / (letterCount + wordSpaces / 2), limit)
    let space = letter < limit ? -(quantum + letter / 2) : (room + letterCount * limit) / wordSpaces
    return (-letter, space, 0)
}

public func CTLineCreateJustifiedLine(
    _ line: CTLine, _ justificationFactor: CGFloat, _ justificationWidth: Double
) -> CTLine? {
    let member = "CTLineCreateJustifiedLine(_:_:_:)"
    let target = CGFloat(justificationWidth)
    guard target >= 0 else { return nil }
    if justificationFactor <= 0 { return CTLine(copying: line) }
    var groups = line.groups(member: member)
    // Only white space, or no character at all: there is nothing to move.
    guard let last = groups.lastIndex(where: { !$0.kind.isBlank }) else { return CTLine(copying: line) }
    let visible = groups[...last].reduce(0) { $0 + $1.advance }
    if target == visible { return CTLine(copying: line) }
    let factor = justificationFactor > 1 ? 1 : justificationFactor
    let room = (target - visible) * factor
    if room < 0 && factor < 1 { return nil }

    let blanks = groups[(last + 1)...]
    guard !groups.contains(where: { $0.kind == .otherBlank }),
          blanks.allSatisfy({ $0.kind == .space }) || blanks.allSatisfy({ $0.kind == .newline })
    else { nashiUnimplemented(member) }
    var letters: [Int] = [], spaces: [Int] = [], doubled: [Int] = []
    for index in 0..<last {
        if groups[index].kind.isSpace {
            if groups[index + 1].kind.isSpace { doubled.append(index) } else { spaces.append(index) }
        } else if !groups[index + 1].kind.isSpace {
            letters.append(index)
        }
    }
    if letters.count + spaces.count + doubled.count == 0 {
        guard room > 0 else { nashiUnimplemented(member) }
        return CTLine(copying: line)
    }
    let fonts = groups.flatMap { $0.glyphs.map(\.font) }
    guard let size = fonts.first?.size, fonts.allSatisfy({ $0 == fonts[0] }) else { nashiUnimplemented(member) }

    var added = Array(repeating: CGFloat(0), count: last)
    if room.isFinite {
        guard let share = shares(room, size: size, letters: letters.count, spaces: spaces.count,
                                 doubled: doubled.count, member: member) else { return nil }
        for index in letters { added[index] = share.letter }
        for index in spaces { added[index] = share.space }
        for index in doubled { added[index] = share.double }
    } else {
        // As recorded for an infinite width and a NaN factor: the letters take their limit and
        // everything else is NaN.
        guard !spaces.isEmpty, doubled.isEmpty, !letters.isEmpty else { nashiUnimplemented(member) }
        added = Array(repeating: .nan, count: last)
        for index in letters { added[index] = size * (room.isNaN ? -11.0 / 128 : 37.0 / 128) }
    }
    for index in 0..<last {
        let count = CGFloat(groups[index].pieces.count)
        for place in groups[index].pieces.indices { groups[index].pieces[place].advance += added[index] / count }
    }
    // Trailing spaces before the line's end take no width.
    for index in groups.indices.dropFirst(last + 1).dropLast() where groups[index].kind == .space {
        for place in groups[index].pieces.indices { groups[index].pieces[place].advance = 0 }
    }
    return CTLine(of: line, composition: LineComposition(groups), length: line.range.length,
                  width: room.isFinite ? visible + room : .nan, trailing: 0)
}
