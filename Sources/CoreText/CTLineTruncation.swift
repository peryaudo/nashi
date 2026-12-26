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
    /// A token none of whose characters has a caret: cutting the line again leaves it out.
    var isDiscarded = false
    /// The attributes its glyphs have, and whether it is of a truncation token.
    var paint: TextPaint? = nil
    var isToken = false

    var isHidden: Bool { !pieces.isEmpty && pieces.allSatisfy(\.isHidden) }
    var length: Int { pieces.reduce(0) { $0 + $1.end - $1.start } }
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
    /// The line was justified from a stripped one: what cutting it again gives is not recorded.
    var isCutUnrecorded = false
    /// Its glyphs are kerned by attribute: where its carets then stand is not recorded.
    let isKerned: Bool
    /// The length of the line that was cut at its end, which can be more than its own.
    var sourceLength: Int?
    /// String indexes, from the line's start, whose offset is not recorded.
    var unknownOffsets: Range<Int>?
    /// String indexes, from the line's start, whose offset is 0.
    var zeroOffsets: Range<Int>?
    /// The index where a token without carets stands between its two offsets.
    var splitOffset: (index: Int, primary: CGFloat, secondary: CGFloat)?

    init(_ groups: [LineGroup]) {
        self.groups = groups
        isKerned = groups.contains { $0.paint?.attributes.kern != nil }
    }

    var glyphCount: Int { groups.reduce(0) { $0 + $1.glyphCount } }
    var fonts: [CTFont] { groups.flatMap { $0.glyphs.map(\.font) } }

    /// As recorded for `sharesFirstWidth`: the first group's advance is shared among all the
    /// characters, and the last of them takes the rest of the line. A supplementary character in
    /// front, or a tab among them, takes all of them into one caret pair. Where none of them has a
    /// caret, the one pair has the indexes 0 and 4294967295.
    private func sharedPieces(member: String) -> [LinePiece] {
        var pieces = groups.flatMap(\.pieces)
        let total = pieces.reduce(0) { $0 + $1.advance }
        let supplementary = groups.map { $0.character.unicodeScalars.contains { $0.value > 0xFFFF } }
        if pieces.allSatisfy(\.isHidden) {
            return [LinePiece(start: 0, end: 1 << 32, natural: total, advance: total)]
        }
        if supplementary.first == true || groups.contains(where: { $0.kind == .tab }) {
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
        guard !isKerned else { nashiUnimplemented(member) }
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

internal extension CTLine {
    /// Whether nothing but kerning by attribute sets the line apart from a plain one.
    private var isOnlyKerned: Bool {
        !isPlain && !cuts && !text.contains("\t") && attributes.allSatisfy {
            $0.font == font && $0.tracking == nil && $0.ligatures == nil && $0.baselineOffset == 0
                && [nil, 0].contains($0.superscript)
        }
    }

    /// The glyphs of a line that is only kerned, each advance with what its attribute adds.
    private func kernedGlyphs(_ font: CTFont, member: String) -> [ShapedGlyph] {
        guard font.hasIdentityMatrix, !isBidirectional else { nashiUnimplemented(member) }
        return shapeLine(text, attributes, member: member).compactMap { glyph in
            guard let face = glyph.face else { return nil }
            guard face === font.face else { nashiUnimplemented(member) }
            return ShapedGlyph(glyph: glyph.glyph, cluster: glyph.cluster,
                               advance: glyph.units + glyph.spacing / glyph.scale,
                               adjustment: glyph.adjustment, offset: glyph.offset)
        }
    }

    /// `kerned` also takes a line with kerning by attribute, which only truncation is recorded for.
    func groups(kerned: Bool = false, member: String) -> [LineGroup] {
        if let composition { return composition.groups }
        guard let font else { return [] }
        let own = kerned && isOnlyKerned ? kernedGlyphs(font, member: member) : glyphs(member: member)
        let shaped = Dictionary(grouping: own, by: \.cluster)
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
                                            character: character, paint: paints[index]))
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
                                            character: character, paint: paints[index]))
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

/// The glyphs of `groups` as one group with one caret pair.
private func onePair(_ groups: [LineGroup], from start: Int, to end: Int) -> LineGroup {
    var x: CGFloat = 0
    var glyphs: [(glyph: ShapedGlyph, font: CTFont, x: CGFloat)] = []
    for group in groups {
        glyphs += group.glyphs.map { ($0.glyph, $0.font, x + $0.x) }
        x += group.advance
    }
    return LineGroup(pieces: [LinePiece(start: start, end: end, natural: x, advance: x)], glyphs: glyphs,
                     glyphCount: groups.reduce(0) { $0 + $1.glyphCount }, kind: groups[0].kind,
                     character: groups[0].character, paint: groups[0].paint, isToken: groups[0].isToken)
}

public func CTLineCreateTruncatedLine(
    _ line: CTLine, _ width: Double, _ truncationType: CTLineTruncationType, _ truncationToken: CTLine?
) -> CTLine? {
    let member = "CTLineCreateTruncatedLine(_:_:_:_:)"
    line.requireExtent(member)
    truncationToken?.requireExtent(member)
    let tokenWidth = truncationToken?.width ?? 0
    let width = CGFloat(width)
    // A NaN width fails too.
    guard width >= 0, !(tokenWidth > width) else { return nil }
    if line.width <= width { return line }
    // Nor are the carets of a right-to-left line that is cut or justified recorded.
    guard line.rightToLeftOffsets == nil, truncationToken?.rightToLeftOffsets == nil else {
        nashiUnimplemented(member)
    }
    guard [.start, .end, .middle].contains(truncationType), line.composition?.isCutUnrecorded != true else {
        nashiUnimplemented(member)
    }
    let groups = line.groups(kerned: true, member: member).filter { !$0.isDiscarded }
    let length = line.range.length
    // Only the trailing white space overflows: the line loses it and gets no token.
    if line.visibleWidth <= width {
        let kept = Array(groups.reversed().drop { $0.kind.isBlank }.reversed())
        let composition = LineComposition(kept)
        composition.isStripped = true
        let keptEnd = kept.last?.pieces.last?.end ?? 0
        composition.zeroOffsets = keptEnd..<max(length + 1, keptEnd)
        return composed(line, composition, length: length)
    }
    // The white space the line ends in does not count against the room.
    let trailing = line.width - line.visibleWidth
    let room = width - tokenWidth + trailing
    let token = truncationToken?.groups(kerned: true, member: member) ?? []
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

    /// The blank characters left out at a cut. Other white space is not recorded there, nor is a
    /// run of them beside a token at a `middle` cut.
    func requireRecorded(_ blanks: [LineGroup.Kind]) {
        guard !blanks.contains(.otherBlank),
              !(truncationType == .middle && hasToken && blanks.count > 1) else { nashiUnimplemented(member) }
    }

    /// Keeps the beginning within `room`, without the blank characters at the cut.
    func keepBeginning(_ room: CGFloat) {
        let count = fitting(groups, room)
        if lostBeginning > 0 {
            head = groups.enumerated().filter { ($0.offset == 0 ? 0 : $0.element.pieces[0].start) < count }
                .map(\.element)
            removedStart = count
        } else {
            head = Array(groups.prefix(count))
            // A character without a caret gives its own index to what follows it.
            let last = head.last?.pieces.last
            removedStart = (last?.isHidden == true ? last?.start : last?.end) ?? 0
        }
        var trimmed = 0
        var blanks: [LineGroup.Kind] = []
        while head.last?.kind.isBlank == true {
            blanks.append(head[head.count - 1].kind)
            trimmed += head.removeLast().length
        }
        requireRecorded(blanks)
        if trimmed > 0 {
            removedStart = head.last?.pieces.last?.end ?? 0
            newLength = length - trimmed
        }
    }

    /// Keeps the end of the line from the `from`th group on, without the blank characters at the cut.
    func keepEnd(from: Int) {
        var from = from
        var blanks: [LineGroup.Kind] = []
        while from < groups.count && (groups[from].kind.isBlank || groups[from].isHidden) {
            if groups[from].kind.isBlank { blanks.append(groups[from].kind) }
            from += 1
        }
        // The white space the line ends in is not at a cut.
        if from < groups.count { requireRecorded(blanks) }
        let trimmed = !blanks.isEmpty
        tail = Array(groups[from...])
        removedEnd = tail.first?.pieces.first?.start ?? length
        guard !trimmed, from > 0, !tail.isEmpty else { return }
        let last = groups[from - 1]
        guard last.pieces.count > 1, !last.isHidden else { return }
        removedEnd = last.pieces[0].end
        let rest = last.pieces.dropFirst().map { LinePiece(start: $0.start, end: $0.end, natural: 0, advance: 0) }
        leftover = LineGroup(pieces: rest, glyphs: [], glyphCount: 0, kind: .ordinary, character: last.character)
    }

    /// Keeps the end within `room`. A character without a caret takes no room here.
    func keepEnd(within room: CGFloat) {
        if isStripped { return keepStrippedEnd(room) }
        // The end is measured without the white space the line ends in, and takes it along.
        let blanks = trailing > 0 ? groups.reversed().prefix { $0.kind.isBlank }.count : 0
        var fitted: CGFloat = 0
        var from = groups.count - blanks
        while from > 0 {
            let group = groups[from - 1]
            fitted += group.isHidden ? 0 : group.advance
            guard fitted <= room else { break }
            from -= 1
        }
        // Where no visible character fits, the white space the line ends in goes too.
        if blanks > 0 && from == groups.count - blanks {
            removedEnd = groups[from].pieces[0].start
            return
        }
        keepEnd(from: from)
        // As recorded for a line that ends in characters without carets: with one the end is as
        // above, with two to six it is the last glyph alone. More are not recorded.
        guard groups.reversed().prefix(while: \.isHidden).count <= 6 else { nashiUnimplemented(member) }
        if groups.suffix(2).allSatisfy(\.isHidden) && !tail.isEmpty { tail = [groups[groups.count - 1]] }
    }

    /// As recorded for a line that only lost its trailing spaces: the kept end is the glyphs from
    /// where the removed range ends, or a space without a caret if there are none, and then the
    /// whole line without carets.
    func keepStrippedEnd(_ room: CGFloat) {
        guard let font = line.font else { nashiUnimplemented(member) }
        removedEnd = length - groups.suffix(fitting(groups.reversed(), room)).reduce(0) { $0 + $1.length }
        func hidden(_ groups: [LineGroup]) -> [LineGroup] {
            groups.map { group in
                var group = group
                for place in group.pieces.indices { group.pieces[place].isHidden = true }
                return group
            }
        }
        var first = groups.filter { $0.pieces[0].start >= removedEnd }
        if first.isEmpty {
            let space = CTLine(text: " ", font: font, paints: [line.paints[0]],
                               location: 0, member: member)
            first = hidden(space.groups(member: member))
        }
        tail = first + hidden(groups)
    }

    switch truncationType {
    case .end:
        keepBeginning(room)
        removedEnd = newLength
    case .start:
        keepEnd(within: room - trailing)
    default:
        keepBeginning(room / 2)
        keepEnd(within: room / 2)
    }
    if (head + tail).contains(where: { $0.kind == .otherBlank }) { nashiUnimplemented(member) }

    // Without a token, the beginning of a line that had lost its own is one caret pair: to the
    // line's end, or for `middle` over one index more than were removed.
    if !hasToken && lostBeginning > 0, let first = head.first {
        let start = first.pieces[0].start
        let end = truncationType == .end ? length : min(length, start + removedEnd - removedStart + 1)
        head = [onePair(head, from: start, to: end)]
    }

    // Where the two ends share characters, the beginning keeps the caret; characters past the
    // line's length have none.
    let shownHead = head.flatMap(\.pieces).filter { !$0.isHidden }
    let headEnd = shownHead.map(\.end).max() ?? 0
    for index in tail.indices {
        for place in tail[index].pieces.indices {
            let start = tail[index].pieces[place].start
            if start < headEnd || start >= newLength { tail[index].pieces[place].isHidden = true }
        }
    }
    let composition: LineComposition
    if hasToken {
        // A token character whose index a kept end has, or that is past the line, has no caret.
        let taken = tail.flatMap(\.pieces).first { !$0.isHidden }?.start ?? newLength
        var inserted = token.map { group in
            var group = group
            group.isToken = true
            for place in group.pieces.indices {
                group.pieces[place].start += removedStart
                group.pieces[place].end += removedStart
                let start = group.pieces[place].start
                group.pieces[place].isHidden = start >= taken
                    || shownHead.contains { $0.start <= start && start < $0.end }
            }
            return group
        }
        let discarded = inserted.allSatisfy(\.isHidden)
        if discarded {
            for index in inserted.indices { inserted[index].isDiscarded = true }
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
        if truncationType == .end { composition.sourceLength = length }
        if discarded && removedStart == removedEnd {
            let before = head.reduce(0) { $0 + $1.advance }
            composition.splitOffset = (removedStart, before, before + tokenWidth)
        }
        // Offsets where the two ends share characters beside a token are not recorded.
        if !tail.isEmpty && removedEnd < removedStart { composition.unknownOffsets = 0..<length + 1 }
    } else if head.isEmpty {
        // Without a token a line that keeps nothing is no line.
        if tail.isEmpty { return nil }
        let kept = (leftover.map { [$0] } ?? []) + tail
        // Behind the first character, a composed one is recorded as one glyph on a Latin letter.
        if kept.dropFirst().contains(where: {
            $0.character.unicodeScalars.count > 1 && $0.kind == .ordinary
                && ($0.glyphCount > 1 || $0.character.unicodeScalars.first!.value >= 0x300)
                && $0.pieces.count == 1
        }) {
            nashiUnimplemented(member)
        }
        if newLength < length {
            // A beginning of blank characters only, left out again, gives the end one caret pair.
            composition = LineComposition([onePair(kept, from: 0, to: newLength)])
        } else {
            composition = LineComposition(kept)
            composition.sharesFirstWidth = true
        }
    } else {
        // The last character before the removed ones takes their indexes.
        let last = head.count - 1
        let piece = head[last].pieces.count - 1
        let start = head[last].pieces[piece].start
        if lostBeginning == 0 { head[last].pieces[piece].end = max(head[last].pieces[piece].end, removedEnd) }
        composition = LineComposition(head + (leftover.map { [$0] } ?? []) + tail)
        if truncationType == .end { composition.zeroOffsets = start + 1..<max(removedEnd, start + 1) }
    }
    return composed(line, composition, length: newLength)
}

/// What each kind of gap gets of the room to add, which is negative to squeeze: a letter before a
/// letter, a space before a letter and a space before a space. The sizes are per point of the
/// spaces' size, and `letters` counts the letter gaps in that size.
private func shares(
    _ room: CGFloat, size: CGFloat, letters: CGFloat, spaces: Int, doubled: Int
) -> (letter: CGFloat, space: CGFloat, double: CGFloat) {
    let wordSpaces = CGFloat(spaces)
    // A space before a space counts twice.
    let weight = wordSpaces + 2 * CGFloat(doubled)
    if weight == 0 { return (room / letters, 0, 0) }
    let quantum = size * (room > 0 ? 1.0 / 2 : 11.0 / 256)
    let limit = size * (room > 0 ? 37.0 : 11.0) / 128
    let sign: CGFloat = room > 0 ? 1 : -1
    let amount = abs(room), base = weight * quantum
    if amount <= base || letters == 0 { return (0, room / weight, 2 * room / weight) }
    let letter = min((amount - base) / (letters + wordSpaces / 2), limit)
    if letter < limit { return (sign * letter, sign * (quantum + letter / 2), sign * 2 * quantum) }
    let space = quantum + limit / 2
    let excess = (amount - letters * limit - wordSpaces * space - CGFloat(doubled) * 2 * quantum) / weight
    return (sign * limit, sign * (space + excess), sign * (2 * quantum + 2 * excess))
}

private enum Script {
    case latin, kana, ideograph, punctuation, fullwidthLatin, fullwidthDigit, other

    /// The classes hold the characters squeezing is recorded for; every other one is `other`. Among
    /// the Latin ones are quotes and dashes that squeeze as letters do.
    init(_ character: Character) {
        // No record squeezes a character written with several scalars.
        guard character.unicodeScalars.count == 1 else {
            self = .other
            return
        }
        let scalar = character.unicodeScalars.first!
        switch scalar.value {
        case 0x21...0x7E, 0xA1...0xAC, 0xAE...0x17F, 0x2E5, 0x2E9, 0x2010, 0x2013...0x2016, 0x2018, 0x2019, 0x201C, 0x201D,
             0x2025, 0x2026, 0x2212:
            self = .latin
        case 0x3041...0x3096, 0x309D...0x309E, 0x30A1...0x30FA, 0x30FD...0x30FE: self = .kana
        case 0x3001, 0x3002, 0x300C...0x3011, 0x301C, 0x30A0, 0x30FB, 0x30FC, 0xFF01, 0xFF08, 0xFF09, 0xFF0C,
             0xFF0E, 0xFF1A, 0xFF1B, 0xFF1F, 0xFF5E:
            self = .punctuation
        case 0xFF10...0xFF19: self = .fullwidthDigit
        case 0xFF21...0xFF3A, 0xFF41...0xFF5A: self = .fullwidthLatin
        default: self = scalar.value == 0x3005 || scalar.properties.isIdeographic ? .ideograph : .other
        }
    }

    var isFullWidth: Bool { self == .ideograph || self == .punctuation }
    var isLetter: Bool { self == .latin || self == .kana || self == .fullwidthLatin }

    /// How much the gap between two characters gives when a line is squeezed, against the gap between
    /// two Latin letters; nil for a pair that is not recorded.
    static func giving(_ first: Script, _ second: Script) -> CGFloat? {
        switch (first, second) {
        case (.fullwidthLatin, .latin), (.latin, .fullwidthLatin), (.fullwidthLatin, .punctuation),
             (.punctuation, .fullwidthLatin):
            return nil
        case (.fullwidthDigit, .fullwidthDigit), (.fullwidthDigit, .ideograph), (.ideograph, .fullwidthDigit):
            return 0
        case (.fullwidthDigit, .fullwidthLatin), (.fullwidthLatin, .fullwidthDigit): return 0.5
        default: break
        }
        if first.isFullWidth && second.isFullWidth { return 0 }
        if first.isLetter && second.isLetter { return 1 }
        if first.isLetter && second.isFullWidth || first.isFullWidth && second.isLetter { return 0.5 }
        return nil
    }
}

public func CTLineCreateJustifiedLine(
    _ line: CTLine, _ justificationFactor: CGFloat, _ justificationWidth: Double
) -> CTLine? {
    let member = "CTLineCreateJustifiedLine(_:_:_:)"
    line.requireExtent(member)
    let target = CGFloat(justificationWidth)
    guard target >= 0 else { return nil }
    if justificationFactor <= 0 { return CTLine(copying: line) }
    // Justification of a kerned cut line is unrecorded.
    guard line.composition?.isKerned != true else { nashiUnimplemented(member) }
    // Carets of a justified right-to-left line are recorded in frames alone.
    guard line.rightToLeftOffsets == nil else { nashiUnimplemented(member) }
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
          blanks.count <= 1 || blanks.count == 2 && blanks.allSatisfy({ $0.kind.isSpace || $0.kind == .ideographicSpace })
            || blanks.drop(while: { $0.kind == .space }).allSatisfy({ $0.kind == .newline })
    else { nashiUnimplemented(member) }
    // Nothing up to the last tab moves, nor a glyph without a caret, nor the last one with a caret.
    let first = groups[..<last].lastIndex { $0.kind == .tab }.map { $0 + 1 } ?? 0
    let shown = max(groups[...last].lastIndex { !$0.isHidden } ?? first, first)
    var letters: [Int] = [], spaces: [Int] = [], doubled: [Int] = [], fullWidth: [Int] = []
    for index in first..<shown where !groups[index].isHidden {
        if groups[index].kind.isSpace {
            if groups[index + 1].kind.isSpace { doubled.append(index) } else { spaces.append(index) }
        } else if !groups[index + 1].kind.isSpace {
            letters.append(index)
        } else if room < 0 && Script(groups[index].character).isFullWidth {
            // Squeezing takes from a full-width character before a space as from a space.
            fullWidth.append(index)
        }
    }
    if letters.count + spaces.count + doubled.count + fullWidth.count == 0 {
        if room < 0 { return nil }
        guard first == 0 else { nashiUnimplemented(member) }
        return CTLine(copying: line)
    }
    // What squeezing does with any other character, the spaces beside it included, is not recorded.
    if room < 0 && groups[first...shown].contains(where: { !$0.kind.isBlank && Script($0.character) == .other }) {
        nashiUnimplemented(member)
    }
    func size(_ index: Int) -> CGFloat {
        guard let size = groups[index].glyphs.first?.font.size ?? line.font?.size else { nashiUnimplemented(member) }
        return size
    }
    // A gap has the mean size of the glyphs beside it.
    func gap(_ index: Int) -> CGFloat { (size(index) + size(index + 1)) / 2 }
    let spaceSizes = Set((spaces + doubled + fullWidth).map(gap))
    guard spaceSizes.count <= 1 else { nashiUnimplemented(member) }
    let unit = spaceSizes.first ?? size(first)

    // Squeezing a line without spaces is recorded only where letters or ideographs stand in it.
    if room < 0 && spaces.isEmpty && doubled.isEmpty {
        let scripts = groups[first...shown].map { Script($0.character) }
        if scripts.contains(.kana) && scripts.allSatisfy({ $0 == .kana || $0 == .punctuation }) {
            nashiUnimplemented(member)
        }
    }

    var added = Array(repeating: CGFloat(0), count: last)
    if !room.isFinite && spaces.count + doubled.count > 0 {
        // As recorded for an infinite width and a NaN factor: the letters take their limit and
        // everything else is NaN.
        guard !spaces.isEmpty, doubled.isEmpty, !letters.isEmpty else { nashiUnimplemented(member) }
        added = Array(repeating: .nan, count: last)
        for index in letters { added[index] = gap(index) * (room.isNaN ? -11.0 / 128 : 37.0 / 128) }
    } else if room < 0 && spaces.count + doubled.count > 0
                && groups[first...shown].contains(where: {
                    [.ideograph, .punctuation, .fullwidthLatin, .fullwidthDigit].contains(Script($0.character))
                }) {
        func script(_ index: Int) -> Script { Script(groups[index].character) }
        // A full-width character before a space gives as a space does, but not one behind a letter.
        var gaps = spaces + doubled
        for index in fullWidth
        where index == 0 || groups[index - 1].kind.isSpace || !script(index - 1).isLetter {
            gaps.append(index)
        }
        /// Whether a run of full-width characters and digits from here ends before a space.
        func standsBeforeSpace(_ start: Int) -> Bool {
            var end = start
            while end < shown && (script(end).isFullWidth || script(end) == .fullwidthDigit) { end += 1 }
            return end > start && groups[end].kind.isSpace
        }
        // Those give up to their first limit, a space before a space twice as much. Then letter gaps
        // give in proportion to `Script.giving`, none from a letter to full-width characters that stand before
        // a space, and a space before a Latin letter or a kana gives half as much as a Latin letter gap.
        // The rest comes from the first ones.
        let quantum = unit * 11 / 256
        var amount = -room
        let count = CGFloat(gaps.count + doubled.count)
        if amount > count * quantum {
            var weights: [(index: Int, weight: CGFloat)] = []
            for index in letters {
                guard let giving = Script.giving(script(index), script(index + 1)) else {
                    nashiUnimplemented(member)
                }
                if giving == 0 || script(index).isLetter && standsBeforeSpace(index + 1) { continue }
                weights.append((index, giving * gap(index) / unit))
            }
            for index in spaces {
                let next = script(index + 1)
                if next.isLetter {
                    weights.append((index, 0.5))
                } else if !next.isFullWidth {
                    nashiUnimplemented(member)
                }
            }
            let total = weights.reduce(0) { $0 + $1.weight }
            if total > 0 {
                let each = min(unit * 11 / 128, (amount - count * quantum) / total)
                for (index, weight) in weights { added[index] -= each * weight }
                amount -= each * total
            }
        }
        for index in gaps { added[index] -= amount / count }
        for index in doubled { added[index] -= amount / count }
    } else {
        var giving: [Int: CGFloat] = [:]
        if room < 0 && spaces.isEmpty && doubled.isEmpty {
            for index in letters {
                guard let gives = Script.giving(Script(groups[index].character), Script(groups[index + 1].character))
                else { nashiUnimplemented(member) }
                giving[index] = gives
            }
            letters = letters.filter { giving[$0] != 0 }
            if letters.isEmpty { return nil }
        }
        let count = letters.reduce(0) { $0 + giving[$1, default: 1] * gap($1) / unit }
        let share = shares(room, size: unit, letters: count, spaces: spaces.count, doubled: doubled.count)
        // Beside spaces, squeezing letter gaps is recorded between Latin letters and between kana.
        if room < 0 && share.letter != 0 && spaces.count + doubled.count > 0 && !letters.allSatisfy({
            Script(groups[$0].character).isLetter && Script(groups[$0 + 1].character).isLetter
        }) {
            nashiUnimplemented(member)
        }
        for index in letters { added[index] = share.letter * giving[index, default: 1] * gap(index) / unit }
        for index in spaces { added[index] = share.space }
        for index in doubled { added[index] = share.double }
    }
    for index in 0..<last {
        let count = CGFloat(groups[index].pieces.count)
        for place in groups[index].pieces.indices { groups[index].pieces[place].advance += added[index] / count }
    }
    // Trailing spaces before the line's end take no width; one before a line break has none either.
    for index in groups.indices.dropFirst(last + 1).dropLast()
    where groups[index].kind.isSpace || groups[index].kind == .ideographicSpace {
        for place in groups[index].pieces.indices {
            groups[index].pieces[place].advance = 0
            if groups[index + 1].kind == .newline { groups[index].pieces[place].natural = 0 }
        }
    }
    let composition = LineComposition(groups)
    composition.sharesFirstWidth = line.composition?.sharesFirstWidth == true
    // The offsets and the stripped state of a truncated source are not recorded after justifying.
    if let source = line.composition {
        composition.isCutUnrecorded = source.isStripped || source.isCutUnrecorded
        if source.zeroOffsets != nil || source.unknownOffsets != nil || source.splitOffset != nil {
            composition.unknownOffsets = 0..<line.range.length + 1
        }
    }
    return CTLine(of: line, composition: composition, length: line.range.length,
                  width: room.isFinite ? visible + room : .nan, trailing: 0)
}
