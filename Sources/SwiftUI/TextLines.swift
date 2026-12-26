// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/CustomFonts.md, O15 and O16: how a text's lines stack and where a cut one ends.

import Foundation
import UIKit
internal import NashiFontBackend

/// The distance from one line's top to the next: of the line spacing and a positive leading the
/// larger counts, and a negative leading counts beside either
/// (docs/spec/SwiftUI/TextModifiers.md, "Line spacing").
internal func lineStep(lineHeight: CGFloat, leading: CGFloat, spacing: CGFloat) -> CGFloat {
    lineHeight + min(leading, 0) + max(leading, spacing, 0)
}

/// A text style's system font has the style's leading
/// (SwiftUI/SystemFont/fonts_heights_of_explicit_lines); a named font's leading does not count.
internal func lineStep(_ font: UIFont, spacing: CGFloat = 0) -> CGFloat {
    lineStep(lineHeight: font.lineHeight, leading: font.fontName.hasPrefix("NashiSystem") ? font.leading : 0, spacing: spacing)
}

internal struct TextLineStack {
    let lineHeight: CGFloat
    let step: CGFloat

    /// Nil for a font whose lines have no finite, positive height.
    init?(font: UIFont, spacing: CGFloat = 0) {
        (lineHeight, step) = (font.lineHeight, lineStep(font, spacing: spacing))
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

/// A shortened line has no white space beside its ellipsis, a no-break space included
/// (docs/spec/SwiftUI/TextModifiers.md, "Blanks beside an ellipsis").
internal func withoutBlanksBeforeCut(_ text: Substring) -> Substring {
    var kept = text
    while kept.last?.isWhitespace == true { kept.removeLast() }
    return kept
}

internal func withoutBlanksAfterCut(_ text: Substring) -> Substring { text.drop(while: \.isWhitespace) }

/// Ends the last of `count` shown lines in an ellipsis when lines are left out, and says whether it did.
@MainActor internal func cutLastLine(of count: Int, lines: inout [String], widths: inout [(full: CGFloat, visible: CGFloat)],
                                     rests: [Substring], mode: Text.TruncationMode = .tail,
                                     limit: CGFloat, width: (String) -> CGFloat) -> Bool {
    guard count < widths.count else { return false }
    let (line, cut) = truncatedLine(rests[count - 1], mode: mode, limit: limit, width: width)
    lines[count - 1] = line
    widths[count - 1] = (cut, cut)
    return true
}

/// The last line of a text that lines are cut from: the rest of its paragraph from the line's start,
/// cut at any character to end in an ellipsis within `limit`
/// (SwiftUI/CustomFonts/wrapped_text_cut_by_height), and its width. The kept characters are as wide
/// as before the cut, kerned against what followed them
/// (SwiftUI/TextModifiers/tightening_slightly_narrow). The search measures no more than a few times
/// what fits on the line, however long the paragraph.
@MainActor internal func truncatedTail(_ rest: Substring, limit: CGFloat, width: (String) -> CGFloat) -> (String, CGFloat) {
    let ellipsis = width("\u{2026}")
    func cut(at end: String.Index) -> (String, CGFloat) {
        let kept = withoutBlanksBeforeCut(rest[..<end])
        let line = String(kept + "\u{2026}")
        guard kept.endIndex < rest.endIndex else { return (line, width(line)) }
        let next = String(rest[kept.endIndex])
        return (line, width(kept + next) - width(next) + ellipsis)
    }
    var fitting = rest.startIndex, stride = 1
    var over: String.Index?
    while over == nil && fitting < rest.endIndex {
        let next = rest.index(fitting, offsetBy: stride, limitedBy: rest.endIndex) ?? rest.endIndex
        if cut(at: next).1 > limit { over = next } else { (fitting, stride) = (next, stride * 2) }
    }
    var span = over.map { rest.distance(from: fitting, to: $0) } ?? 0
    while span > 1 {
        let half = span / 2
        let middle = rest.index(fitting, offsetBy: half)
        if cut(at: middle).1 <= limit { (fitting, span) = (middle, span - half) } else { span = half }
    }
    return cut(at: fitting)
}

extension Text {
    @MainActor internal static func baselines(_ text: String, font: UIFont, face: FontFace, proposal: CGSize,
                                              alignment: TextAlignment, direction: LayoutDirection,
                                              modifiers: TextLayoutModifiers = .init()) -> TextBaselines? {
        let laid = layout(text, font: font, face: face, proposal: proposal, alignment: alignment, direction: direction, modifiers: modifiers)
        return TextBaselines(lines: laid.lines.count, font: laid.font, scale: UIScreen.main.scale, spacing: modifiers.spacing)
    }
}
