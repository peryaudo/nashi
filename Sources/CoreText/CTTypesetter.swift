// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiFontBackend
internal import NashiRuntime

public class CTTypesetter: Hashable {
    internal let text: NSAttributedString
    internal let font: CTFont?
    internal let paints: [TextPaint]
    // Bridged once: each read of an attributed string's text can copy it whole.
    internal let string: NSString
    private let units: [UInt16]
    private let breakOffsets: Set<Int>?

    internal init(_ text: NSAttributedString, member: String) {
        self.text = NSAttributedString(attributedString: text)
        (font, paints) = lineStyle(self.text, member: member)
        let plain = self.text.string
        string = plain as NSString
        units = Array(plain.utf16)
        breakOffsets = lineBreakOffsets(plain)
    }

    public static func == (lhs: CTTypesetter, rhs: CTTypesetter) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    /// The leading characters of the units from `start` to `limit`: those of at least `length`
    /// units, or all of them. A half of a surrogate pair that the range cuts reads as the
    /// replacement character, which is one unit too.
    private func characters(from start: Int, limit: Int, length: Int) -> (characters: [Character], all: Bool) {
        var stop = start + min(length, limit - start)
        while true {
            if stop < limit && UTF16.isLeadSurrogate(units[stop - 1]) { stop += 1 }
            var characters = Array(String(decoding: units[start..<stop], as: UTF16.self))
            if stop == limit { return (characters, true) }
            // What follows can still extend the last character read.
            characters.removeLast()
            if characters.reduce(0, { $0 + $1.utf16.count }) >= length { return (characters, false) }
            stop += min(stop - start, limit - stop)
        }
    }

    /// The units from `start` through the first hard break, or up to `limit`.
    internal func lineCount(from start: Int, limit: Int) -> Int {
        var end = start
        while end < limit {
            let unit = units[end]
            end += 1
            if let scalar = Unicode.Scalar(unit), Character(scalar).isLineSeparator {
                if unit == 0x0D && end < limit && units[end] == 0x0A { end += 1 }
                break
            }
        }
        return end - start
    }

    /// The character of the text that holds the unit at `index`.
    internal func composedCharacter(at index: Int) -> (range: NSRange, text: String) {
        let range = string.rangeOfComposedCharacterSequence(at: index)
        return (range, string.substring(with: range))
    }

    /// Whether an end of `range` falls between the halves of a surrogate pair.
    private func cuts(_ range: Range<Int>) -> Bool {
        [range.lowerBound, range.upperBound].contains {
            $0 > 0 && $0 < units.count && UTF16.isTrailSurrogate(units[$0]) && UTF16.isLeadSurrogate(units[$0 - 1])
        }
    }

    /// The character behind `index`, for the last glyph before it to kern with. There is none
    /// when `index` cuts a character of the text.
    private func following(_ index: Int) -> String {
        guard index < units.count else { return "" }
        let character = composedCharacter(at: index)
        return character.range.location == index ? character.text : ""
    }

    /// Whether the text goes on at `index` in another font, which nothing kerns across.
    private func changesFont(at index: Int) -> Bool {
        index > 0 && index < paints.count && paints[index - 1].attributes.font != paints[index].attributes.font
    }

    /// What of `following` can kern with a line of `text` that ends at `end`: nothing in another
    /// font, or when a glyph would join them.
    private func apart(_ text: String, _ following: String, at end: Int, member: String) -> String {
        guard end > 0, !changesFont(at: end) else { return "" }
        return paints[end - 1].attributes.font.face.joins(text, following, member: member) ? "" : following
    }

    /// The line of the units in `range`, whose string range is at `location`.
    internal func line(_ range: Range<Int>, following: String, tabOrigin: CGFloat = 0, member: String) -> CTLine {
        // A range may end inside a character of the text, whose units then count once each.
        let text = String(decoding: units[range], as: UTF16.self)
        return CTLine(text: text, font: range.isEmpty ? nil : paints[range.lowerBound].attributes.font,
                      paints: Array(paints[range]),
                      location: range.isEmpty ? 0 : range.lowerBound,
                      following: apart(text, following, at: range.upperBound, member: member), cuts: cuts(range),
                      tabOrigin: tabOrigin, member: member)
    }

    /// The line a caller asks for: a length of 0 goes on to the end of the string.
    internal func line(_ range: CFRange, member: String) -> CTLine {
        precondition(range.location >= 0 && range.location <= units.count && range.length >= 0)
        precondition(range.length <= units.count - range.location)
        let end = range.length == 0 ? units.count : range.location + range.length
        let line = line(range.location..<end, following: following(end), member: member)
        // A right-to-left base direction is recorded in frames alone.
        guard line.paragraph?.baseWritingDirection != 1 else { nashiUnimplemented(member) }
        return line
    }

    /// The number of units from `start`, and no further than `limit`, that a line of `width`
    /// takes. A line breaks between words; a cluster break falls between any two characters.
    internal func breakCount(from start: Int, limit: Int, width: Double, cluster: Bool,
                             tabOrigin: CGFloat = 0, member: String) -> Int {
        precondition(start >= 0 && start <= limit && limit <= units.count)
        // No answer says what a NaN width or a rotated or sheared font breaks.
        guard !width.isNaN, font?.isUpright != false, let breakOffsets else { nashiUnimplemented(member) }
        guard font != nil else { return 0 }
        // Only as much of the text as the line reaches is read, so framing stays linear in it.
        var chars: [Character] = []
        var offsets = [start]
        var all = false
        var end = 0
        var opportunity = 0
        /// Reads until the character at `index` is there, if the text has one.
        func reach(_ index: Int) {
            while !all && index >= chars.count {
                let read = characters(from: start, limit: limit, length: max(32, 2 * (offsets[chars.count] - start)))
                for char in read.characters[chars.count...] {
                    offsets.append(offsets[offsets.count - 1] + char.utf16.count)
                    chars.append(char)
                }
                all = read.all
            }
        }
        while true {
            // The character at `end` and the one behind it.
            reach(end + 1)
            guard end < chars.count else { break }
            let char = chars[end]
            if char.isLineSeparator {
                // A cluster break takes the CR and the LF of a pair one at a time.
                return offsets[end] - start + (cluster && char == "\r\n" ? 1 : char.utf16.count)
            }
            let candidate = String(decoding: units[start..<offsets[end + 1]], as: UTF16.self)
            var next = offsets[end + 1] < limit ? String(chars[end + 1]) : ""
            // A line is fitted with what its last character makes with the next one; a cluster
            // break takes the characters by themselves.
            if cluster {
                next = apart(candidate, next, at: offsets[end + 1], member: member)
            } else if changesFont(at: offsets[end + 1]) {
                next = ""
            }
            let line = CTLine(text: candidate, font: paints[start].attributes.font,
                              paints: Array(paints[start..<offsets[end + 1]]), location: start, following: next,
                              cuts: cuts(start..<offsets[end + 1]), tabOrigin: tabOrigin, member: member)
            if Double(cluster ? line.width : line.fittingWidth) > width {
                if !cluster && opportunity > 0 {
                    end = opportunity
                } else if end == 0 {
                    // At least one character, and in a line break the spaces that hang behind it and
                    // the hard break that follows them.
                    end = 1
                    while !cluster {
                        reach(end)
                        guard end < chars.count && chars[end].isTrailingSpace else { break }
                        end += 1
                    }
                    if !cluster && end < chars.count && chars[end].isLineSeparator { end += 1 }
                }
                break
            }
            end += 1
            if breakOffsets.contains(offsets[end]) { opportunity = end }
        }
        return offsets[end] - start
    }

    internal func suggest(_ start: CFIndex, _ width: Double, cluster: Bool, member: String) -> CFIndex {
        breakCount(from: start, limit: units.count, width: width, cluster: cluster, member: member)
    }
}

public func CTTypesetterCreateWithAttributedString(_ string: CFAttributedString) -> CTTypesetter {
    CTTypesetter(string, member: "CTTypesetterCreateWithAttributedString(_:)")
}

public func CTTypesetterCreateWithAttributedStringAndOptions(
    _ string: CFAttributedString, _ options: CFDictionary?
) -> CTTypesetter? {
    let member = "CTTypesetterCreateWithAttributedStringAndOptions(_:_:)"
    guard options == nil else { nashiUnimplemented(member) }
    return CTTypesetter(string, member: member)
}

public func CTTypesetterCreateLine(_ typesetter: CTTypesetter, _ stringRange: CFRange) -> CTLine {
    typesetter.line(stringRange, member: "CTTypesetterCreateLine(_:_:)")
}

// The offset changes nothing about a line or a break of text without tabs.
public func CTTypesetterCreateLineWithOffset(
    _ typesetter: CTTypesetter, _ stringRange: CFRange, _ offset: Double
) -> CTLine {
    typesetter.line(stringRange, member: "CTTypesetterCreateLineWithOffset(_:_:_:)")
}

public func CTTypesetterSuggestLineBreak(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double
) -> CFIndex {
    typesetter.suggest(startIndex, width, cluster: false, member: "CTTypesetterSuggestLineBreak(_:_:_:)")
}

public func CTTypesetterSuggestLineBreakWithOffset(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double
) -> CFIndex {
    typesetter.suggest(startIndex, width, cluster: false,
                       member: "CTTypesetterSuggestLineBreakWithOffset(_:_:_:_:)")
}

public func CTTypesetterSuggestClusterBreak(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double
) -> CFIndex {
    typesetter.suggest(startIndex, width, cluster: true,
                       member: "CTTypesetterSuggestClusterBreak(_:_:_:)")
}

public func CTTypesetterSuggestClusterBreakWithOffset(
    _ typesetter: CTTypesetter, _ startIndex: CFIndex, _ width: Double, _ offset: Double
) -> CFIndex {
    typesetter.suggest(startIndex, width, cluster: true,
                       member: "CTTypesetterSuggestClusterBreakWithOffset(_:_:_:_:)")
}

public func CTFramesetterCreateWithTypesetter(_ typesetter: CTTypesetter) -> CTFramesetter {
    CTFramesetter(typesetter, member: "CTFramesetterCreateWithTypesetter(_:)")
}

public func CTFramesetterGetTypesetter(_ framesetter: CTFramesetter) -> CTTypesetter {
    framesetter.typesetter
}

public func CTFrameGetPath(_ frame: CTFrame) -> CGPath { frame.path }
