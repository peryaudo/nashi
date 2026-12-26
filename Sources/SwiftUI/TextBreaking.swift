// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/TextLineBreaks.md: where a paragraph's lines break, and the layouts kept.

import Foundation
import UIKit
internal import NashiFontBackend
internal import NashiRuntime

/// Values made before, so that the same is not made again. All go when `capacity` is reached.
internal struct RecentValues<Key: Hashable, Value> {
    private var values: [Key: Value] = [:]
    private let capacity: Int

    init(capacity: Int = 256) { self.capacity = capacity }

    subscript(key: Key) -> Value? {
        get { values[key] }
        set {
            if values.count >= capacity && values[key] == nil { values.removeAll() }
            values[key] = newValue
        }
    }
}

/// What a plain text's layout follows from. The value keeps the face alive.
internal struct TextLayoutKey: Hashable {
    var text: String
    var font: UIFont
    var tracked: CGFloat?
    var face: ObjectIdentifier
    var proposal: [CGFloat]
    var alignment: TextAlignment
    var direction: LayoutDirection
    var lineLimit: Int?
    var lineFloor: Int?
    var spacing: CGFloat
    var truncation: Text.TruncationMode
    var kerning: CGFloat
    var scale: CGFloat
}

@MainActor internal var textLayouts = RecentValues<TextLayoutKey, (face: FontFace, result: TextLayoutResult)>()

/// What the face of a character in a text follows from. The value keeps both faces alive.
internal struct FallbackKey: Hashable {
    var face: ObjectIdentifier
    var bold: Bool
    var tracked: CGFloat?
    var character: Character
}

// Enough for the characters of long texts in a few fonts.
@MainActor internal var fallbackFaces = RecentValues<FallbackKey, (asked: FontFace, chosen: FontFace)>(capacity: 16384)

extension Text {
    /// The lines of a paragraph wider than `limit`. A line ends at the last place ICU allows a
    /// break at (UAX #14) with what is before it fitting, its trailing spaces aside; where no
    /// place does, after the last character that fits. `width` is measured a few times per line.
    static func wrapped(_ line: Substring, limit: CGFloat, width: (Substring) -> CGFloat) -> [Substring] {
        guard let offsets = lineBreakOffsets(String(line)) else { nashiUnimplemented("Text line breaking") }
        // Where each character starts, the line's end, and which of these are places for a break.
        var characters: [String.Index] = [line.startIndex]
        var places: [Int] = []
        var offset = 0
        var index = line.startIndex
        while index < line.endIndex {
            offset += line[index].utf16.count
            line.formIndex(after: &index)
            if offsets.contains(offset) || index == line.endIndex { places.append(characters.count) }
            characters.append(index)
        }
        var wrapped: [Substring] = []
        var start = 0, place = 0
        while start < characters.count - 1 {
            while places[place] <= start { place += 1 }
            func fits(_ end: Int) -> Bool {
                var part = line[characters[start]..<characters[end]]
                while part.last?.isWhitespace == true { part.removeLast() }
                return width(part) <= limit
            }
            let count = longest(places.count - place) { fits(places[place + $0 - 1]) }
            var end = count > 0 ? places[place + count - 1]
                : start + max(1, longest(places[place] - start) { fits(start + $0) })
            // Spaces stay on the line they follow.
            while end < characters.count - 1 && line[characters[end]].isWhitespace { end += 1 }
            wrapped.append(line[characters[start]..<characters[end]])
            start = end
        }
        return movingShortEnd(wrapped, of: line, width: width)
    }

    // The only word of a line: its one part between spaces, or the one of several that has a letter or a digit.
    private static func loneWord(_ line: Substring) -> Substring? {
        let parts = line.split(whereSeparator: \.isWhitespace)
        let words = parts.count == 1 ? parts : parts.filter { $0.contains { $0.isLetter || $0.isNumber } }
        return words.count == 1 ? words[0] : nil
    }

    // Two lines with one word on the second take the word before it down, if that narrows the
    // widest line (SwiftUI/Text memo, "Short final words"). Longer texts keep their breaks
    // (SwiftUI/TextContents/sum_wrapping).
    private static func movingShortEnd(_ lines: [Substring], of line: Substring,
                                       width: (Substring) -> CGFloat) -> [Substring] {
        guard lines.count == 2, loneWord(lines[1]) != nil else { return lines }
        let words = lines[0].split(whereSeparator: \.isWhitespace)
        guard words.count >= 2, let word = words.last else { return lines }
        let moved = [lines[0][..<word.startIndex], line[word.startIndex..<lines[1].endIndex]]
        func widest(_ parts: [Substring]) -> CGFloat {
            parts.map { width(Substring($0.reversed().drop(while: \.isWhitespace).reversed())) }.max() ?? 0
        }
        return widest(moved) < widest(lines) ? moved : lines
    }
}
