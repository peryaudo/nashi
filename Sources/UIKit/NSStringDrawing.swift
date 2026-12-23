// SPDX-License-Identifier: Apache-2.0

// Declarations of docs/spec/UIKit/StringMeasurement.md.
import Foundation
import CoreGraphics
internal import NashiRuntime
internal import NashiFontBackend

@frozen public struct NSStringDrawingOptions: OptionSet, Sendable, BitwiseCopyable {
    public let rawValue: Int
    public init(rawValue: Int) { self.rawValue = rawValue }

    public static var usesLineFragmentOrigin: NSStringDrawingOptions { NSStringDrawingOptions(rawValue: 1) }
    public static var usesFontLeading: NSStringDrawingOptions { NSStringDrawingOptions(rawValue: 2) }
    public static var usesDeviceMetrics: NSStringDrawingOptions { NSStringDrawingOptions(rawValue: 8) }
    public static var truncatesLastVisibleLine: NSStringDrawingOptions { NSStringDrawingOptions(rawValue: 32) }
    public static var optionsResolvesNaturalAlignmentWithBaseWritingDirection: NSStringDrawingOptions {
        NSStringDrawingOptions(rawValue: 512)
    }
}

open class NSStringDrawingContext: NSObject {
    private var minimum: CGFloat = 0
    fileprivate var usedScaleFactor: CGFloat = 0
    fileprivate var usedBounds = CGRect.zero

    open var minimumScaleFactor: CGFloat {
        get { minimum }
        set { minimum = newValue }
    }
    open var actualScaleFactor: CGFloat { usedScaleFactor }
    open var totalBounds: CGRect { usedBounds }
}

extension NSString {
    public func boundingRect(with size: CGSize, options: NSStringDrawingOptions = [],
                             attributes: [NSAttributedString.Key: Any]? = nil,
                             context: NSStringDrawingContext?) -> CGRect {
        TextMeasurement(self as String, attributes: attributes,
                        member: "NSString.boundingRect(with:options:attributes:context:)")
            .bounds(size, options: options, context: context)
    }
}

extension NSAttributedString {
    public func size() -> CGSize {
        TextMeasurement(self, member: "NSAttributedString.size()").size()
    }
    public func boundingRect(with size: CGSize, options: NSStringDrawingOptions = [],
                             context: NSStringDrawingContext?) -> CGRect {
        TextMeasurement(self, member: "NSAttributedString.boundingRect(with:options:context:)")
            .bounds(size, options: options, context: context)
    }
}

/// The measures of one string, by the rules of docs/spec/UIKit/StringMeasurement.md.
struct TextMeasurement {
    private var characters: [Character] = []
    /// One font per character.
    private var fonts: [UIFont] = []
    /// The font of an empty string; nil stands for the default font.
    private var emptyFont: UIFont?
    private let member: String

    init(_ string: String, attributes: [NSAttributedString.Key: Any]?, member: String) {
        self.member = member
        characters = Array(string)
        let font = attributes.flatMap { $0.isEmpty ? nil : Self.font(in: $0, member: member) }
        if characters.isEmpty {
            emptyFont = font
        } else {
            guard let font else { nashiUnimplemented(member) }
            fonts = Array(repeating: font, count: characters.count)
        }
    }

    init(_ text: NSAttributedString, member: String) {
        self.member = member
        characters = Array(text.string)
        var run = NSRange(location: 0, length: 0)
        var font: UIFont?
        var location = 0
        for character in characters {
            if location >= NSMaxRange(run) {
                font = Self.font(in: text.attributes(at: location, effectiveRange: &run), member: member)
            }
            fonts.append(font!)
            location += character.utf16.count
        }
    }

    private static func font(in attributes: [NSAttributedString.Key: Any], member: String) -> UIFont {
        guard attributes.count == 1, let font = attributes[.font] as? UIFont else { nashiUnimplemented(member) }
        return font
    }

    private struct Line {
        var range: Range<Int>
        var terminator: Int?
        /// The end of the hard line this line was cut from.
        var paragraphEnd: Int
    }

    private struct Metrics {
        var ascent: CGFloat
        var descent: CGFloat
        /// Nil when it is not known.
        var leading: CGFloat?
    }

    private static func isLineEnd(_ character: Character) -> Bool {
        ["\n", "\r", "\r\n", "\u{000C}", "\u{0085}", "\u{2028}", "\u{2029}"].contains(character)
    }

    private static func isSpace(_ character: Character) -> Bool {
        character == "\t" || (character.isWhitespace && !character.isNewline)
    }

    private var hardLines: [Line] {
        var lines: [Line] = []
        var start = 0
        for index in characters.indices where Self.isLineEnd(characters[index]) {
            lines.append(Line(range: start..<index, terminator: index, paragraphEnd: index))
            start = index + 1
        }
        lines.append(Line(range: start..<characters.count, terminator: nil, paragraphEnd: characters.count))
        return lines
    }

    /// Calls `body` with each stretch of one font between tabs and the position it starts at,
    /// and returns the advance of the whole. `body` returns the advance of its stretch.
    private func walk(_ text: [Character], _ textFonts: [UIFont],
                      _ body: (String, UIFont, CGFloat) -> CGFloat) -> CGFloat {
        var x: CGFloat = 0
        var start = 0
        while start < text.count {
            if text[start] == "\t" {
                // Twelve default tab stops, 28 points apart.
                guard x < 336 else { nashiUnimplemented(member) }
                x = (x / 28).rounded(.down) * 28 + 28
                start += 1
                continue
            }
            var end = start + 1
            while end < text.count, text[end] != "\t", textFonts[end].isEqual(textFonts[start]) { end += 1 }
            // A vertical tab has no width and ends no line.
            let stretch = String(text[start..<end].filter { $0 != "\u{000B}" })
            let font = textFonts[start]
            guard font.face.supports(stretch, canonicalForms: {
                [$0.precomposedStringWithCanonicalMapping, $0.decomposedStringWithCanonicalMapping]
            }) else { nashiUnimplemented(member) }
            x += body(stretch, font, x)
            start = end
        }
        return x
    }

    private func width(_ text: [Character], _ textFonts: [UIFont]) -> CGFloat {
        walk(text, textFonts) { stretch, font, _ in
            font.face.measure(stretch, member: member).0 * font.pointSize / CGFloat(font.face.units)
        }
    }

    private func width(_ range: Range<Int>) -> CGFloat {
        width(Array(characters[range]), Array(fonts[range]))
    }

    private func wrapped(_ paragraph: Line, to limit: CGFloat) -> [Line] {
        guard width(paragraph.range) > limit else { return [paragraph] }
        let text = characters[paragraph.range].map { $0 == "\u{000B}" ? "\u{0300}" : $0 }
        var offsets = [0]
        for character in text { offsets.append(offsets.last! + character.utf16.count) }
        guard let breaks = lineBreakOffsets(String(text)) else { nashiUnimplemented(member) }
        var lines: [Line] = []
        var start = paragraph.range.lowerBound
        while start < paragraph.range.upperBound {
            var end = start
            var opportunity = start
            while end < paragraph.range.upperBound {
                var visible = end + 1
                while visible > start, Self.isSpace(characters[visible - 1]) { visible -= 1 }
                if width(start..<visible) > limit {
                    if opportunity > start { end = opportunity }
                    if end == start { end += 1 }
                    break
                }
                end += 1
                if breaks.contains(offsets[end - paragraph.range.lowerBound]) { opportunity = end }
            }
            let last = end == paragraph.range.upperBound
            lines.append(Line(range: start..<end, terminator: last ? paragraph.terminator : nil,
                              paragraphEnd: paragraph.paragraphEnd))
            start = end
        }
        return lines
    }

    private func metrics(_ lineFonts: [UIFont]) -> Metrics {
        guard !lineFonts.isEmpty else {
            // The default font: Helvetica at 12 points, as the empty_size golden records it.
            return Metrics(ascent: 11.040234, descent: 2.759766, leading: nil)
        }
        return Metrics(ascent: lineFonts.map(\.ascender).max()!, descent: lineFonts.map { -$0.descender }.max()!,
                       leading: lineFonts.map(\.leading).max()!)
    }

    /// A line takes its height from its own characters; an empty one from the line end that
    /// makes it, or, after the last line end, from that one.
    private func metrics(_ line: Line) -> Metrics {
        if !line.range.isEmpty { return metrics(Array(fonts[line.range])) }
        if let terminator = line.terminator { return metrics([fonts[terminator]]) }
        if let last = fonts.last { return metrics([last]) }
        return metrics(emptyFont.map { [$0] } ?? [])
    }

    private func leading(_ metrics: Metrics, _ options: NSStringDrawingOptions) -> CGFloat {
        guard options.contains(.usesFontLeading) else { return 0 }
        guard let leading = metrics.leading else { nashiUnimplemented(member) }
        return leading
    }

    /// The last visible line cut to end in an ellipsis: its advance and its metrics.
    private func truncated(_ line: Line, to limit: CGFloat) -> (width: CGFloat, metrics: Metrics) {
        let start = line.range.lowerBound
        var end = line.paragraphEnd
        while true {
            let font = end > start ? fonts[end - 1] : fonts[min(start, fonts.count - 1)]
            let advance = width(Array(characters[start..<end]) + ["\u{2026}"], Array(fonts[start..<end]) + [font])
            if advance <= limit || end == start {
                return (advance, metrics(Array(fonts[start..<end]) + [font]))
            }
            end -= 1
        }
    }

    /// The rectangle of the ink of one line, from its baseline origin.
    private func ink(_ range: Range<Int>) -> CGRect {
        var union = CGRect.zero
        _ = walk(Array(characters[range]), Array(fonts[range])) { stretch, font, x in
            let scale = font.pointSize / CGFloat(font.face.units)
            let (boxes, advance) = font.face.inkBoxes(stretch, member: member)
            for box in boxes {
                let placed = CGRect(x: x + box.origin.x * scale, y: box.origin.y * scale,
                                    width: box.width * scale, height: box.height * scale)
                if union == .zero {
                    union = placed
                } else {
                    let minX = min(union.minX, placed.minX), minY = min(union.minY, placed.minY)
                    union = CGRect(x: minX, y: minY, width: max(union.maxX, placed.maxX) - minX,
                                   height: max(union.maxY, placed.maxY) - minY)
                }
            }
            return advance * scale
        }
        return union
    }

    func size() -> CGSize {
        bounds(CGSize(width: CGFloat.infinity, height: .infinity), options: .usesLineFragmentOrigin, context: nil).size
    }

    func bounds(_ limit: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?) -> CGRect {
        let rect = layout(limit, options: options, minimumScaleFactor: context?.minimumScaleFactor ?? 0)
        context?.usedScaleFactor = 1
        context?.usedBounds = rect
        return rect
    }

    private func layout(_ limit: CGSize, options: NSStringDrawingOptions, minimumScaleFactor: CGFloat) -> CGRect {
        guard !limit.width.isNaN, !limit.height.isNaN else { nashiUnimplemented(member) }
        // A width that is not positive sets no limit.
        let widthLimit = limit.width > 0 ? limit.width : .infinity
        let hard = hardLines

        guard options.contains(.usesLineFragmentOrigin) else {
            // One line from its baseline: the first, whatever the height allows.
            let line = hard[0]
            if options.contains(.usesDeviceMetrics) {
                let rect = ink(line.range)
                guard rect.width <= widthLimit else { nashiUnimplemented(member) }
                return rect
            }
            let metrics = metrics(line)
            let gap = leading(metrics, options)
            return CGRect(x: 0, y: -(metrics.descent + gap), width: min(width(line.range), widthLimit),
                          height: metrics.ascent + metrics.descent + gap)
        }

        let lines = hard.flatMap { wrapped($0, to: widthLimit) }
        var height: CGFloat = 0
        var kept: [(width: CGFloat, height: CGFloat)] = []
        for line in lines {
            let metrics = metrics(line)
            let lineHeight = metrics.ascent + metrics.descent + leading(metrics, options)
            if !kept.isEmpty {
                // What a height that is not positive means for several lines is not known.
                guard limit.height > 0 else { nashiUnimplemented(member) }
                if height + lineHeight > limit.height { break }
            }
            height += lineHeight
            kept.append((width(line.range), lineHeight))
        }
        let dropped = kept.count < lines.count
        // How far measuring shrinks text that does not fit is not known.
        if !(minimumScaleFactor <= 0 || minimumScaleFactor >= 1) && (dropped || lines.count > hard.count) {
            nashiUnimplemented("NSStringDrawingContext.minimumScaleFactor")
        }
        if dropped && options.contains(.truncatesLastVisibleLine) {
            let (advance, metrics) = truncated(lines[kept.count - 1], to: widthLimit)
            let lineHeight = metrics.ascent + metrics.descent + leading(metrics, options)
            height += lineHeight - kept[kept.count - 1].height
            kept[kept.count - 1] = (advance, lineHeight)
        }
        if options.contains(.usesDeviceMetrics) && lines.count == 1 {
            var rect = ink(lines[0].range)
            guard rect.width <= widthLimit else { nashiUnimplemented(member) }
            rect.origin.y = 0
            return rect
        }
        return CGRect(x: 0, y: 0, width: kept.map { min($0.width, widthLimit) }.max()!, height: height)
    }
}
