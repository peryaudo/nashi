// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/CustomFonts.md, O15 and O16: how a text's lines stack and where a cut one ends.

import Foundation
import UIKit
internal import NashiFontBackend

/// The distance from one line's top to the next: a text style's system font adds the style's leading
/// (SwiftUI/SystemFont/fonts_heights_of_explicit_lines); a named font's leading does not count.
internal func lineStep(_ font: UIFont) -> CGFloat {
    font.fontName.hasPrefix("NashiSystem") ? font.lineHeight + font.leading : font.lineHeight
}

internal struct TextLineStack {
    let lineHeight: CGFloat
    let step: CGFloat

    /// Nil for a font whose lines have no finite, positive height.
    init?(font: UIFont) {
        (lineHeight, step) = (font.lineHeight, lineStep(font))
        guard lineHeight.isFinite, lineHeight > 0, step.isFinite, step > 0 else { return nil }
    }

    /// How many of `lines` lines a proposed height shows, at least one.
    func count(of lines: Int, in height: CGFloat) -> Int {
        guard height.isFinite else { return lines }
        let further = min(CGFloat(lines), max(0, (height - lineHeight) / step))
        return min(lines, 1 + Int(further))
    }

    func height(of lines: Int) -> CGFloat { CGFloat(lines - 1) * step + lineHeight }
}

/// Ends the last of `count` shown lines in an ellipsis when lines are left out, and says whether it did.
@MainActor internal func cutLastLine(of count: Int, lines: inout [String], widths: inout [(full: CGFloat, visible: CGFloat)],
                                     rests: [Substring], limit: CGFloat, width: (String) -> CGFloat) -> Bool {
    guard count < widths.count else { return false }
    lines[count - 1] = truncatedTail(rests[count - 1], limit: limit, width: width)
    let cut = width(lines[count - 1])
    widths[count - 1] = (cut, cut)
    return true
}

/// The last line of a text that lines are cut from: the rest of its paragraph from the line's start,
/// cut at any character to end in an ellipsis within `limit`
/// (SwiftUI/CustomFonts/wrapped_text_cut_by_height). The search measures no more than a few times
/// what fits on the line, however long the paragraph.
@MainActor private func truncatedTail(_ rest: Substring, limit: CGFloat, width: (String) -> CGFloat) -> String {
    func cut(at end: String.Index) -> String {
        var kept = rest[..<end]
        while kept.last?.isWhitespace == true { kept.removeLast() }
        return kept + "\u{2026}"
    }
    var fitting = rest.startIndex, stride = 1
    var over: String.Index?
    while over == nil && fitting < rest.endIndex {
        let next = rest.index(fitting, offsetBy: stride, limitedBy: rest.endIndex) ?? rest.endIndex
        if width(cut(at: next)) > limit { over = next } else { (fitting, stride) = (next, stride * 2) }
    }
    var span = over.map { rest.distance(from: fitting, to: $0) } ?? 0
    while span > 1 {
        let half = span / 2
        let middle = rest.index(fitting, offsetBy: half)
        if width(cut(at: middle)) <= limit { (fitting, span) = (middle, span - half) } else { span = half }
    }
    return cut(at: fitting)
}

extension Text {
    @MainActor internal static func baselines(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
                                              alignment: TextAlignment, direction: LayoutDirection) -> TextBaselines? {
        let lines = layout(text, font: font, face: face, proposal: proposal, alignment: alignment, direction: direction).lines
        return TextBaselines(lines: lines.count, font: font, scale: UIScreen.main.scale)
    }
}
