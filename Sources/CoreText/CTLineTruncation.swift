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
    /// A piece whose string index another one has: it takes its room but has no caret.
    var isHidden = false
}

/// The characters one glyph cluster draws. They are kept or cut together.
internal struct LineGroup {
    enum Kind {
        case space, noBreakSpace, ideographicSpace, newline, tab, otherBlank, ordinary

        var isBlank: Bool { self != .ordinary }
        var isSpace: Bool { self == .space || self == .noBreakSpace }
    }

    var pieces: [LinePiece]
    /// The glyphs, each with its x from the group's origin.
    var glyphs: [(glyph: ShapedGlyph, font: CTFont, x: CGFloat)]
    var glyphCount: Int
    var kind: Kind
    var character: Character

    var advance: CGFloat { pieces.reduce(0) { $0 + $1.advance } }
}

/// The groups of a truncated or justified line, in logical order.
internal final class LineComposition {
    let groups: [LineGroup]
    /// The line was cut without a token and kept no beginning: its carets are not where its
    /// glyphs are.
    var sharesFirstWidth = false
    /// The line only lost its trailing white space.
    var isStripped = false
    /// String indexes, from the line's start, whose offset is not recorded.
    var unknownOffsets: Range<Int>?
    /// String indexes, from the line's start, whose offset is 0.
    var zeroOffsets: Range<Int>?

    init(_ groups: [LineGroup]) { self.groups = groups }

    var glyphCount: Int { groups.reduce(0) { $0 + $1.glyphCount } }
    var fonts: [CTFont] { groups.flatMap { $0.glyphs.map(\.font) } }

    /// As recorded for `sharesFirstWidth`: the first group's advance is shared among all the
    /// characters, and the last of them takes the rest of the line. A supplementary character in
    /// front takes all of them into one caret pair.
    private func sharedPieces(member: String) -> [LinePiece] {
        var pieces = groups.flatMap(\.pieces)
        let total = pieces.reduce(0) { $0 + $1.advance }
        let supplementary = groups.map { $0.character.unicodeScalars.contains { $0.value > 0xFFFF } }
        if supplementary.first == true {
            return [LinePiece(start: pieces[0].start, end: pieces[pieces.count - 1].end,
                              natural: total, advance: total)]
        }
        guard !supplementary.contains(true) else { nashiUnimplemented(member) }
        let share = groups[0].advance / CGFloat(pieces.count)
        for place in pieces.indices {
            let width = place == pieces.count - 1 ? total - share * CGFloat(place) : share
            pieces[place].natural = width
            pieces[place].advance = width
        }
        return pieces
    }

    /// The carets stand in visual order. Between two neighbours the edge is halfway from where the
    /// first glyph's own width ends to where the second begins.
    func caretUnits(member: String) -> [CaretUnit] {
        var origin: CGFloat = 0
        var placed: [(piece: LinePiece, origin: CGFloat)] = []
        for piece in sharesFirstWidth ? sharedPieces(member: member) : groups.flatMap(\.pieces) {
            if !piece.isHidden { placed.append((piece, origin.isFinite ? origin : .nan)) }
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
                // As recorded: a glyph at a NaN position adds only its height, one at an infinite
                // position nothing.
                if box.origin.x.isInfinite { continue }
                if box.origin.x.isNaN, let first = boxes.first {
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
    case "\t": return .tab
    default:
        if character.isLineSeparator { return .newline }
        return character.isWhitespace ? .otherBlank : .ordinary
    }
}

private extension CTLine {
    func groups(member: String) -> [LineGroup] {
        if let composition {
            guard !composition.groups.contains(where: { $0.pieces.contains(where: \.isHidden) })
            else { nashiUnimplemented(member) }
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
                    groups.append(LineGroup(pieces: [piece], glyphs: [], glyphCount: 1, kind: kind,
                                            character: character))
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
                    groups.append(LineGroup(pieces: [first], glyphs: placed, glyphCount: own.count, kind: kind,
                                            character: character))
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
    guard !groups.contains(where: { $0.kind == .tab }) else { nashiUnimplemented(member) }
    let length = line.range.length
    // Only the trailing white space overflows: the line loses it and gets no token.
    if line.visibleWidth <= width {
        let kept = Array(groups.reversed().drop { $0.kind.isBlank }.reversed())
        let composition = LineComposition(kept)
        composition.isStripped = true
        let removedFrom = (kept.last?.pieces.last?.end ?? 0) + 1
        composition.unknownOffsets = removedFrom..<max(length, removedFrom)
        return composed(line, composition, length: length)
    }
    // The white space the line ends in does not count against the room.
    let trailing = line.width - line.visibleWidth
    let room = width - tokenWidth + trailing
    let token = truncationToken?.groups(member: member) ?? []
    let hasToken = token.contains { $0.glyphCount > 0 }
    let isStripped = line.composition?.isStripped == true
    // A line that shares its first width lost its beginning: the indexes before its first glyph
    // are that glyph's when it is cut again.
    let lostBeginning = line.composition?.sharesFirstWidth == true ? groups.first?.pieces.first?.start ?? 0 : 0

    var head: [LineGroup] = []
    var tail: [LineGroup] = []
    /// Where the removed range begins and ends, from the line's start.
    var removedStart = 0
    var removedEnd = length
    var newLength = length
    // A glyph cut off before the kept end leaves its later characters behind, without width.
    var leftover: LineGroup?

    /// The kept beginning within `room` and where the removed range begins.
    func beginning(_ room: CGFloat) -> (groups: [LineGroup], end: Int) {
        let count = fitting(groups, room)
        if lostBeginning > 0 && count > 0 {
            guard count <= lostBeginning else { nashiUnimplemented(member) }
            return ([groups[0]], count)
        }
        let kept = Array(groups.prefix(count))
        return (kept, kept.last?.pieces.last?.end ?? 0)
    }

    /// Takes the end of the line from the `from`th group on.
    func end(from: Int) {
        tail = Array(groups[from...])
        removedEnd = tail.first?.pieces.first?.start ?? length
        guard from > 0, !tail.isEmpty else { return }
        let last = groups[from - 1]
        guard last.pieces.count > 1 else { return }
        removedEnd = last.pieces[0].end
        let rest = last.pieces.dropFirst().map { LinePiece(start: $0.start, end: $0.end, natural: 0, advance: 0) }
        leftover = LineGroup(pieces: rest, glyphs: [], glyphCount: 0, kind: .ordinary, character: last.character)
    }

    /// As recorded for a line that only lost its trailing spaces: the kept end is a space and then
    /// the whole line, none of it with carets.
    func strippedEnd(_ room: CGFloat) {
        guard let font = line.font else { nashiUnimplemented(member) }
        removedEnd = length - groups.suffix(fitting(groups.reversed(), room))
            .reduce(0) { $0 + $1.pieces.reduce(0) { $0 + $1.end - $1.start } }
        let space = CTLine(text: " ", font: font, location: 0, member: member).groups(member: member)
        tail = (space + groups).map { group in
            var group = group
            for place in group.pieces.indices { group.pieces[place].isHidden = true }
            return group
        }
    }

    switch truncationType {
    case .end:
        var (kept, start) = beginning(room)
        let keptEnd = kept.last?.pieces.last?.end ?? 0
        var trimmed = false
        while kept.last?.kind.isBlank == true {
            kept.removeLast()
            trimmed = true
        }
        head = kept
        removedStart = trimmed ? kept.last?.pieces.last?.end ?? 0 : start
        removedEnd = lostBeginning > 0 ? length : removedStart + length - keptEnd
        newLength = removedEnd
    case .start:
        if isStripped {
            strippedEnd(room)
            break
        }
        var from = groups.count - fitting(groups.reversed(), room)
        var trimmed = false
        while from < groups.count && groups[from].kind.isBlank {
            from += 1
            trimmed = true
        }
        if trimmed {
            tail = Array(groups[from...])
            removedEnd = tail.first?.pieces.first?.start ?? length
        } else {
            end(from: from)
        }
    default:
        let half = room / 2
        (head, removedStart) = beginning(half)
        if head.last?.kind.isBlank == true { nashiUnimplemented(member) }
        if isStripped {
            strippedEnd(half)
            break
        }
        // The end is measured without the white space the line ends in, and takes it along. The
        // two ends may then share characters.
        let blanks = trailing > 0 ? groups.reversed().prefix { $0.kind.isBlank }.count : 0
        let count = fitting(groups.dropLast(blanks).reversed(), half)
        if blanks > 0 && count == 0 { nashiUnimplemented(member) }
        end(from: groups.count - blanks - count)
        if tail.first?.kind.isBlank == true { nashiUnimplemented(member) }
    }
    if (head + tail).contains(where: { $0.kind == .otherBlank }) { nashiUnimplemented(member) }

    // Where the two ends share characters, the beginning keeps the caret.
    let headEnd = head.last?.pieces.last?.end ?? 0
    for index in tail.indices {
        for place in tail[index].pieces.indices where tail[index].pieces[place].start < headEnd {
            tail[index].pieces[place].isHidden = true
        }
    }
    let composition: LineComposition
    if hasToken {
        // A token character whose index the kept end has, or that is past the line, has no caret.
        let taken = tail.first?.pieces.first(where: { !$0.isHidden })?.start ?? length
        var inserted = token.map { group in
            var group = group
            for place in group.pieces.indices {
                group.pieces[place].start += removedStart
                group.pieces[place].end += removedStart
                group.pieces[place].isHidden = group.pieces[place].start >= taken
            }
            return group
        }
        let last = inserted.count - 1
        let piece = inserted[last].pieces.count - 1
        var zero: Range<Int>?
        if !inserted[last].pieces[piece].isHidden {
            inserted[last].pieces[piece].end = removedEnd
            let start = inserted[last].pieces[piece].start
            if truncationType == .end { zero = start + 1..<max(removedEnd, start + 1) }
        }
        composition = LineComposition(head + inserted + (leftover.map { [$0] } ?? []) + tail)
        composition.zeroOffsets = zero
    } else if head.isEmpty {
        // Without a token a line that keeps nothing is no line.
        if tail.isEmpty { return nil }
        composition = LineComposition((leftover.map { [$0] } ?? []) + tail)
        composition.sharesFirstWidth = true
    } else {
        // The last character before the removed ones takes their indexes.
        let last = head.count - 1
        let piece = head[last].pieces.count - 1
        let start = head[last].pieces[piece].start
        head[last].pieces[piece].end = max(head[last].pieces[piece].end, removedEnd)
        composition = LineComposition(head + (leftover.map { [$0] } ?? []) + tail)
        if truncationType == .end { composition.zeroOffsets = start + 1..<max(removedEnd, start + 1) }
    }
    // Offsets where the two ends share characters are not recorded.
    if !tail.isEmpty && removedEnd < removedStart { composition.unknownOffsets = 0..<length + 1 }
    return composed(line, composition, length: newLength)
}

/// What each kind of gap gets of the room to add, which is negative to squeeze: a letter before a
/// letter, a space before a letter and a space before a space. The sizes are per point of the font.
private func shares(
    _ room: CGFloat, size: CGFloat, letters: Int, spaces: Int, doubled: Int
) -> (letter: CGFloat, space: CGFloat, double: CGFloat) {
    let wordSpaces = CGFloat(spaces), letterCount = CGFloat(letters)
    // A space before a space counts twice.
    let weight = wordSpaces + 2 * CGFloat(doubled)
    if weight == 0 { return (room / letterCount, 0, 0) }
    let quantum = size * (room > 0 ? 1.0 / 2 : 11.0 / 256)
    let limit = size * (room > 0 ? 37.0 : 11.0) / 128
    let sign: CGFloat = room > 0 ? 1 : -1
    let amount = abs(room), base = weight * quantum
    if amount <= base || letters == 0 { return (0, room / weight, 2 * room / weight) }
    let letter = min((amount - base) / (letterCount + wordSpaces / 2), limit)
    if letter < limit { return (sign * letter, sign * (quantum + letter / 2), sign * 2 * quantum) }
    let space = quantum + limit / 2
    let excess = (amount - letterCount * limit - wordSpaces * space - CGFloat(doubled) * 2 * quantum) / weight
    return (sign * limit, sign * (space + excess), sign * (2 * quantum + 2 * excess))
}

/// Whether squeezing moves the gap between two characters: it does between Latin ones and between
/// an ideograph and a kana, and does not between two ideographs. Other pairs are not recorded.
private func squeezes(_ first: Character, _ second: Character, member: String) -> Bool {
    let scalars = [first.unicodeScalars.first!, second.unicodeScalars.first!]
    if scalars.allSatisfy({ $0.value < 0x2E80 }) { return true }
    let ideographs = scalars.filter { $0.properties.isIdeographic }.count
    if ideographs == 2 { return false }
    // Hiragana and katakana letters.
    guard ideographs == 1, scalars.contains(where: {
        (0x3041...0x3096).contains($0.value) || (0x30A1...0x30FA).contains($0.value)
    }) else { nashiUnimplemented(member) }
    return true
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

    // At the end: spaces and then line breaks, or one other blank character.
    let blanks = groups[(last + 1)...]
    guard !groups.contains(where: { $0.kind == .otherBlank }),
          blanks.count <= 1 || blanks.drop(while: { $0.kind == .space }).allSatisfy({ $0.kind == .newline })
    else { nashiUnimplemented(member) }
    // Nothing up to the last tab moves.
    let first = groups[..<last].lastIndex { $0.kind == .tab }.map { $0 + 1 } ?? 0
    var letters: [Int] = [], spaces: [Int] = [], doubled: [Int] = []
    for index in first..<last {
        if groups[index].kind.isSpace {
            if groups[index + 1].kind.isSpace { doubled.append(index) } else { spaces.append(index) }
        } else if !groups[index + 1].kind.isSpace {
            letters.append(index)
        }
    }
    let gaps = letters.count + spaces.count + doubled.count
    if gaps == 0 {
        guard room > 0, first == 0 else { nashiUnimplemented(member) }
        return CTLine(copying: line)
    }
    let fonts = groups.flatMap { $0.glyphs.map(\.font) }
    guard let size = fonts.first?.size, fonts.allSatisfy({ $0.size == size }) else { nashiUnimplemented(member) }

    var added = Array(repeating: CGFloat(0), count: last)
    if !room.isFinite && spaces.count + doubled.count > 0 {
        // As recorded for an infinite width and a NaN factor: the letters take their limit and
        // everything else is NaN.
        guard !spaces.isEmpty, doubled.isEmpty, !letters.isEmpty else { nashiUnimplemented(member) }
        added = Array(repeating: .nan, count: last)
        for index in letters { added[index] = size * (room.isNaN ? -11.0 / 128 : 37.0 / 128) }
    } else {
        if room < 0 && spaces.isEmpty && doubled.isEmpty {
            // Without a space the letters give no more than their limit.
            let limit = size * 11 / 128
            if -room > CGFloat(letters.count) * limit { return nil }
            letters = letters.filter { squeezes(groups[$0].character, groups[$0 + 1].character, member: member) }
            if -room > CGFloat(letters.count) * limit { return nil }
        }
        let share = shares(room, size: size, letters: letters.count, spaces: spaces.count, doubled: doubled.count)
        // How squeezing shares letter gaps beside spaces is recorded for Latin characters only.
        if room < 0 && share.letter != 0 && spaces.count + doubled.count > 0 && !letters.allSatisfy({
            [groups[$0], groups[$0 + 1]].allSatisfy { $0.character.unicodeScalars.first!.value < 0x2E80 }
        }) {
            nashiUnimplemented(member)
        }
        for index in letters { added[index] = share.letter }
        for index in spaces { added[index] = share.space }
        for index in doubled { added[index] = share.double }
    }
    for index in 0..<last {
        let count = CGFloat(groups[index].pieces.count)
        for place in groups[index].pieces.indices { groups[index].pieces[place].advance += added[index] / count }
    }
    // Trailing spaces before the line's end take no width; one before a line break has none either.
    for index in groups.indices.dropFirst(last + 1).dropLast() where groups[index].kind == .space {
        for place in groups[index].pieces.indices {
            groups[index].pieces[place].advance = 0
            if groups[index + 1].kind == .newline { groups[index].pieces[place].natural = 0 }
        }
    }
    let composition = LineComposition(groups)
    composition.sharesFirstWidth = line.composition?.sharesFirstWidth == true
    return CTLine(of: line, composition: composition, length: line.range.length,
                  width: room.isFinite ? visible + room : .nan, trailing: 0)
}
