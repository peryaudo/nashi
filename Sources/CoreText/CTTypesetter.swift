// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiFontBackend
internal import NashiRuntime

public class CTTypesetter: Hashable {
    internal let text: NSAttributedString
    internal let font: CTFont?
    internal let paints: [TextPaint]
    private let units: [UInt16]
    private let breakOffsets: Set<Int>?

    internal init(_ text: NSAttributedString, member: String) {
        self.text = NSAttributedString(attributedString: text)
        (font, paints) = lineStyle(self.text, member: member)
        units = Array(self.text.string.utf16)
        breakOffsets = lineBreakOffsets(self.text.string)
    }

    public static func == (lhs: CTTypesetter, rhs: CTTypesetter) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    /// The characters of the units in `range`. A half of a surrogate pair that the range cuts
    /// reads as the replacement character, which is one unit too.
    private func characters(_ range: Range<Int>) -> [Character] {
        Array(String(decoding: units[range], as: UTF16.self))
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
        let string = text.string as NSString
        guard index < units.count, string.rangeOfComposedCharacterSequence(at: index).location == index
        else { return "" }
        return String(string.substring(with: string.rangeOfComposedCharacterSequence(at: index)))
    }

    /// What of `following` can kern with a line of `text`: nothing when a glyph would join them.
    private func apart(_ text: String, _ following: String, member: String) -> String {
        font?.face.joins(text, following, member: member) == true ? "" : following
    }

    /// The line of the units in `range`, whose string range is at `location`.
    internal func line(_ range: Range<Int>, following: String, member: String) -> CTLine {
        // A range may end inside a character of the text, whose units then count once each.
        let text = String(decoding: units[range], as: UTF16.self)
        return CTLine(text: text, font: range.isEmpty ? nil : font, paints: range.map { paints[$0] },
                      location: range.isEmpty ? 0 : range.lowerBound,
                      following: apart(text, following, member: member), cuts: cuts(range), member: member)
    }

    /// The line a caller asks for: a length of 0 goes on to the end of the string.
    internal func line(_ range: CFRange, member: String) -> CTLine {
        precondition(range.location >= 0 && range.location <= units.count && range.length >= 0)
        precondition(range.length <= units.count - range.location)
        let end = range.length == 0 ? units.count : range.location + range.length
        return line(range.location..<end, following: following(end), member: member)
    }

    /// The number of units from `start`, and no further than `limit`, that a line of `width`
    /// takes. A line breaks between words; a cluster break falls between any two characters.
    internal func breakCount(from start: Int, limit: Int, width: Double, cluster: Bool,
                             member: String) -> Int {
        precondition(start >= 0 && start <= limit && limit <= units.count)
        // No answer says what a NaN width or a rotated or sheared font breaks.
        guard !width.isNaN, font?.isUpright != false, let breakOffsets else { nashiUnimplemented(member) }
        guard let font else { return 0 }
        let chars = characters(start..<limit)
        var offsets = [start]
        for char in chars { offsets.append(offsets.last! + char.utf16.count) }
        var end = 0
        var opportunity = 0
        while end < chars.count {
            let char = chars[end]
            if char.isLineSeparator {
                // A cluster break takes the CR and the LF of a pair one at a time.
                return offsets[end] - start + (cluster && char == "\r\n" ? 1 : char.utf16.count)
            }
            let candidate = String(decoding: units[start..<offsets[end + 1]], as: UTF16.self)
            var next = offsets[end + 1] < limit ? String(chars[end + 1]) : ""
            // A line is fitted with what its last character makes with the next one; a cluster
            // break takes the characters by themselves.
            if cluster { next = apart(candidate, next, member: member) }
            let line = CTLine(text: candidate, font: font, paints: [], location: start, following: next,
                              cuts: cuts(start..<offsets[end + 1]), member: member)
            if Double(cluster ? line.width : line.fittingWidth) > width {
                if !cluster && opportunity > 0 {
                    end = opportunity
                } else if end == 0 {
                    // At least one character, with the spaces that hang behind it.
                    end = 1
                    while !cluster && end < chars.count && chars[end].isTrailingSpace { end += 1 }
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
