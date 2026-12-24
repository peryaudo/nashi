// SPDX-License-Identifier: Apache-2.0

// docs/spec/SwiftUI/CustomFonts.md, "Baselines".

import Foundation
import UIKit

internal enum TextBaseline: UInt8, Sendable { case unaligned, first, last }

extension VerticalAlignment {
    internal var baseline: TextBaseline { TextBaseline(rawValue: baselineValue)! }
}

/// The baselines a view with text offers, from its top. A view without one is aligned by its bottom.
internal struct TextBaselines {
    var first: CGFloat
    var last: CGFloat

    init(first: CGFloat, last: CGFloat) { (self.first, self.last) = (first, last) }

    /// A text's baselines: the ascender to the nearest pixel below the top of its line, which is
    /// the line steps before it rounded up to a pixel.
    init?(lines: Int, font: UIFont, scale: CGFloat) {
        guard lines > 0 else { return nil }
        first = (font.ascender * scale).rounded() / scale
        last = (CGFloat(lines - 1) * lineStep(font) * scale).rounded(.up) / scale + first
    }

    /// A container has the topmost first baseline and the bottommost last one of its children.
    static func combined(_ children: [TextBaselines]) -> TextBaselines? {
        guard let first = children.map(\.first).min(), let last = children.map(\.last).max() else { return nil }
        return TextBaselines(first: first, last: last)
    }

    func offset(by distance: CGFloat) -> TextBaselines {
        TextBaselines(first: first + distance, last: last + distance)
    }

    subscript(_ baseline: TextBaseline) -> CGFloat { baseline == .first ? first : last }
}

/// The distance from one line's top to the next: a text style's system font adds the style's leading
/// (SwiftUI/SystemFont/fonts_heights_of_explicit_lines); a named font's leading does not count.
internal func lineStep(_ font: UIFont) -> CGFloat {
    font.fontName.hasPrefix("NashiSystem") ? font.lineHeight + font.leading : font.lineHeight
}

extension ViewLayout {
    /// This layout with the baselines of `inner`, placed in the frame it gives a size.
    func withBaselines(of inner: ViewLayout, frame: (@MainActor (CGSize) -> CGRect)? = nil) -> ViewLayout {
        var result = self
        guard let baselines = inner.baselines else { return result }
        result.baselines = { size in
            let placed = frame?(size) ?? CGRect(origin: .zero, size: size)
            return baselines(placed.size)?.offset(by: placed.minY)
        }
        return result
    }

    /// The tops that bring the chosen baselines of views of these sizes together, and the height they take.
    static func alignedTops(_ children: [ViewLayout], sizes: [CGSize], by baseline: TextBaseline) -> (tops: [CGFloat], height: CGFloat) {
        let guides = zip(children, sizes).map { child, size in child.baselines?(size)?[baseline] ?? size.height }
        let lowest = guides.max() ?? 0
        let tops = guides.map { lowest - $0 }
        return (tops, zip(tops, sizes).map { $0 + $1.height }.max() ?? 0)
    }
}

/// The last line of a text that lines are cut from: the rest of its paragraph from the line's start,
/// cut at any character to end in an ellipsis within `limit`
/// (SwiftUI/CustomFonts/wrapped_text_cut_by_height).
@MainActor internal func truncatedTail(_ line: String, limit: CGFloat, width: (String) -> CGFloat) -> String {
    var kept = Substring(line)
    while true {
        while kept.last?.isWhitespace == true { kept.removeLast() }
        let truncated = kept + "\u{2026}"
        if kept.isEmpty || width(String(truncated)) <= limit { return String(truncated) }
        kept.removeLast()
    }
}
