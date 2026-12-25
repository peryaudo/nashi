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
            .bounds(size, options: options, context: context, shrinks: false)
    }
}

extension NSAttributedString {
    public func size() -> CGSize {
        TextMeasurement(self, member: "NSAttributedString.size()").size()
    }
    public func boundingRect(with size: CGSize, options: NSStringDrawingOptions = [],
                             context: NSStringDrawingContext?) -> CGRect {
        TextMeasurement(self, member: "NSAttributedString.boundingRect(with:options:context:)")
            .bounds(size, options: options, context: context, shrinks: true)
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
        // These measures use the face's own advances, not what a descriptor puts in their place.
        guard attributes.count == 1, let font = attributes[.font] as? UIFont, font.adjustment.matrix == nil,
              font.adjustment.fixedAdvance == nil, font.adjustment.featureSettings == nil else {
            nashiUnimplemented(member)
        }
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
        var leading: CGFloat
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
                      _ body: (String, UIFont, [(face: FontFace, text: String)], CGFloat, Range<Int>) -> CGFloat) -> CGFloat {
        var x: CGFloat = 0
        var start = 0
        while start < text.count {
            if text[start] == "\t" {
                // Twelve default tab stops, 28 points apart; past the last a tab has no width.
                if x < 336 { x = (x / 28).rounded(.down) * 28 + 28 }
                start += 1
                continue
            }
            var end = start + 1
            while end < text.count, text[end] != "\t", textFonts[end].isEqual(textFonts[start]) { end += 1 }
            // A vertical tab has no width and ends no line.
            let stretch = String(text[start..<end].filter { $0 != "\u{000B}" })
            let font = textFonts[start]
            guard let runs = font.runs(stretch) else { nashiUnimplemented(member) }
            x += body(stretch, font, runs, x, start..<end)
            start = end
        }
        return x
    }

    /// The advance of `text`; its last glyph is kerned against `following`, if any.
    private func width(_ text: [Character], _ textFonts: [UIFont],
                       following: (character: Character, font: UIFont)? = nil) -> CGFloat {
        walk(text, textFonts) { _, font, runs, _, range in
            var next = ""
            if let following, range.upperBound == text.count, following.font.isEqual(font),
               following.character != "\t", following.character != "\u{000B}" {
                next = String(following.character)
            }
            // What follows is context for the last run only, and only if the same face draws it.
            let nextFace = next.isEmpty ? nil : font.runs(next)?.first?.face
            return runs.enumerated().reduce(0) { total, item in
                let (index, run) = item
                let joins = index == runs.count - 1 && nextFace === run.face
                return total + run.face.measure(run.text, following: joins ? next : "", member: member).0
                    * font.pointSize / CGFloat(run.face.units)
            }
        }
    }

    private func width(_ range: Range<Int>) -> CGFloat {
        width(Array(characters[range]), Array(fonts[range]))
    }

    /// The width of a wrapped line, which keeps the kerning with the rest of its hard line.
    private func width(_ line: Line, trimmed: Bool) -> CGFloat {
        var end = line.range.upperBound
        while trimmed, end > line.range.lowerBound, Self.isSpace(characters[end - 1]) { end -= 1 }
        let start = line.range.lowerBound
        return width(Array(characters[start..<end]), Array(fonts[start..<end]),
                     following: end < line.paragraphEnd ? (characters[end], fonts[end]) : nil)
    }

    /// The lines of one hard line, and whether one of them had to end inside a word.
    private func wrapped(_ paragraph: Line, to limit: CGFloat) -> (lines: [Line], splitsWord: Bool) {
        guard width(paragraph.range) > limit else { return ([paragraph], false) }
        let text = characters[paragraph.range].map { $0 == "\u{000B}" ? "\u{0300}" : $0 }
        var offsets = [0]
        for character in text { offsets.append(offsets.last! + character.utf16.count) }
        guard let breaks = lineBreakOffsets(String(text)) else { nashiUnimplemented(member) }
        var lines: [Line] = []
        var splitsWord = false
        var start = paragraph.range.lowerBound
        while start < paragraph.range.upperBound {
            var end = start
            var opportunity = start
            while end < paragraph.range.upperBound {
                var visible = end + 1
                while visible > start, Self.isSpace(characters[visible - 1]) { visible -= 1 }
                let candidate = Line(range: start..<visible, terminator: nil, paragraphEnd: paragraph.paragraphEnd)
                if width(candidate, trimmed: false) > limit {
                    if opportunity > start { end = opportunity } else { splitsWord = true }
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
        return (lines, splitsWord)
    }

    private func metrics(_ lineFonts: [UIFont]) -> Metrics {
        guard !lineFonts.isEmpty else {
            // The default font, Helvetica at 12 points: docs/spec/UIKit/StringMeasurement.md, U2.
            return Metrics(ascent: 11.040234, descent: 2.759766, leading: 0)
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
        options.contains(.usesFontLeading) ? metrics.leading : 0
    }

    private func height(_ line: Line, _ options: NSStringDrawingOptions) -> CGFloat {
        let metrics = metrics(line)
        return metrics.ascent + metrics.descent + leading(metrics, options)
    }

    /// The last visible line cut to end in an ellipsis: its advance and its metrics.
    private func truncated(_ line: Line, to limit: CGFloat) -> (width: CGFloat, metrics: Metrics) {
        let start = line.range.lowerBound
        func cut(at end: Int) -> (width: CGFloat, fonts: [UIFont]) {
            var end = end
            // White space before the ellipsis is left out.
            while end > start, Self.isSpace(characters[end - 1]) { end -= 1 }
            let font = end > start ? fonts[end - 1] : fonts[min(start, fonts.count - 1)]
            let cutFonts = Array(fonts[start..<end]) + [font]
            return (width(Array(characters[start..<end]) + ["\u{2026}"], cutFonts), cutFonts)
        }
        // Doubling and then halving shapes only prefixes near the length that fits, however
        // long the hard line is.
        var fitting = start
        var tooLong = line.paragraphEnd + 1
        var step = max(1, line.range.count)
        while fitting + 1 < tooLong {
            let end = tooLong > line.paragraphEnd
                ? min(start + step, line.paragraphEnd) : fitting + (tooLong - fitting) / 2
            if cut(at: end).width <= limit { fitting = end } else { tooLong = end }
            step *= 2
        }
        let result = cut(at: fitting)
        return (result.width, metrics(result.fonts))
    }

    /// The rectangle of the ink of one line, from its baseline origin.
    private func ink(_ range: Range<Int>) -> CGRect {
        var union = CGRect.zero
        _ = walk(Array(characters[range]), Array(fonts[range])) { stretch, font, runs, x, _ in
            // The ink of a fallback face's glyphs is not established.
            guard runs.allSatisfy({ $0.face === font.face }) else { nashiUnimplemented(member) }
            let scale = font.pointSize / CGFloat(font.face.units)
            let (boxes, advance) = font.face.inkBoxes(stretch, member: member)
            for box in boxes {
                let placed = CGRect(x: x + box.x * scale, y: box.y * scale,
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
        bounds(CGSize(width: CGFloat.infinity, height: .infinity), options: .usesLineFragmentOrigin,
               context: nil, shrinks: false).size
    }

    /// `shrinks` is whether the method honors the context's minimum scale factor.
    func bounds(_ limit: CGSize, options: NSStringDrawingOptions, context: NSStringDrawingContext?,
                shrinks: Bool) -> CGRect {
        let minimum = shrinks ? context?.minimumScaleFactor ?? 0 : 0
        let (rect, scale) = layout(limit, options: options, minimumScaleFactor: minimum)
        context?.usedScaleFactor = scale
        context?.usedBounds = rect
        return rect
    }

    private func layout(_ limit: CGSize, options: NSStringDrawingOptions,
                        minimumScaleFactor: CGFloat) -> (CGRect, scale: CGFloat) {
        guard !limit.width.isNaN, !limit.height.isNaN else { nashiUnimplemented(member) }
        // A width that is not positive sets no limit, and neither does a height of zero.
        let limit = CGSize(width: limit.width > 0 ? limit.width : .infinity,
                           height: limit.height == 0 ? .infinity : limit.height)
        // A minimum outside 0...1 asks for no shrinking; NaN is not known to ask for anything.
        if !(minimumScaleFactor <= 0 || minimumScaleFactor >= 1), !characters.isEmpty,
           wrappedHeight(to: limit.width, options: options).height > limit.height {
            return shrunk(to: limit, options: options, minimum: minimumScaleFactor)
        }
        return (arranged(in: limit, options: options), 1)
    }

    /// The height of all the lines, whatever the limit, and whether one ends inside a word.
    /// Without fragment origin there is one line, which is not wrapped.
    private func wrappedHeight(to width: CGFloat,
                               options: NSStringDrawingOptions) -> (height: CGFloat, splitsWord: Bool) {
        guard options.contains(.usesLineFragmentOrigin) else { return (height(hardLines[0], options), false) }
        var total: CGFloat = 0
        var splits = false
        for paragraph in hardLines {
            let (lines, splitsWord) = wrapped(paragraph, to: width)
            splits = splits || splitsWord
            for line in lines { total += height(line, options) }
        }
        return (total, splits)
    }

    /// The rectangle of the text at its own sizes.
    private func arranged(in limit: CGSize, options: NSStringDrawingOptions) -> CGRect {
        let hard = hardLines

        guard options.contains(.usesLineFragmentOrigin) else {
            // One line from its baseline: the first, whatever the height allows.
            let line = hard[0]
            if options.contains(.usesDeviceMetrics) { return ink(line.range) }
            let metrics = metrics(line)
            let gap = leading(metrics, options)
            return CGRect(x: 0, y: -(metrics.descent + gap), width: min(width(line, trimmed: false), limit.width),
                          height: metrics.ascent + metrics.descent + gap)
        }

        let lines = hard.flatMap { wrapped($0, to: limit.width).lines }
        let heights = lines.map { height($0, options) }

        // Device metrics give a single line's ink. Of several lines they take every one whatever
        // the height, unless the last visible one is to be cut.
        if options.contains(.usesDeviceMetrics) && lines.count == 1 {
            var rect = ink(lines[0].range)
            guard rect.width <= limit.width else { nashiUnimplemented(member) }
            rect.origin.y = 0
            return rect
        }
        if options.contains(.usesDeviceMetrics) && !options.contains(.truncatesLastVisibleLine) {
            return CGRect(x: 0, y: 0, width: lines.map { min(width($0, trimmed: false), limit.width) }.max()!,
                          height: heights.reduce(0, +))
        }

        // Only whole lines within the height are kept, and always one.
        var height = heights[0]
        var count = 1
        while count < lines.count, height + heights[count] <= limit.height {
            height += heights[count]
            count += 1
        }
        var widths = lines[..<count].map { width($0, trimmed: false) }
        if count < lines.count {
            if options.contains(.truncatesLastVisibleLine) {
                let (advance, metrics) = truncated(lines[count - 1], to: limit.width)
                height += metrics.ascent + metrics.descent + leading(metrics, options) - heights[count - 1]
                widths[count - 1] = advance
            } else {
                // The line before the dropped ones leaves its trailing white space out.
                widths[count - 1] = width(lines[count - 1], trimmed: true)
            }
        }
        return CGRect(x: 0, y: 0, width: widths.map { min($0, limit.width) }.max()!, height: height)
    }

    /// The same text with every point size multiplied by `scale`, to the nearest quarter point.
    private func scaled(by scale: CGFloat) -> TextMeasurement {
        var copy = self
        copy.fonts = fonts.map { font in
            let size = (font.pointSize * scale * 4).rounded() / 4
            guard size > 0 else { nashiUnimplemented(member) }
            return font.withSize(size)
        }
        return copy
    }

    /// The fit of docs/spec/UIKit/StringMeasurement.md, "Shrinking": the largest factor found by
    /// halving at which the text fits the height without ending a line inside a word.
    private func shrunk(to limit: CGSize, options: NSStringDrawingOptions,
                        minimum: CGFloat) -> (CGRect, scale: CGFloat) {
        guard !minimum.isNaN else { nashiUnimplemented("NSStringDrawingContext.minimumScaleFactor") }
        func fits(_ text: TextMeasurement) -> Bool {
            let wrapped = text.wrappedHeight(to: limit.width, options: options)
            return !wrapped.splitsWord && wrapped.height <= limit.height
        }
        var low = minimum
        var high: CGFloat = 1
        var steps = 0
        // Halving stops under a hundredth, but goes on to seven steps while nothing above the
        // minimum has fitted.
        while high - low >= 0.01 || (low == minimum && steps < 7) {
            let middle = (low + high) / 2
            if fits(scaled(by: middle)) { low = middle } else { high = middle }
            steps += 1
        }
        let text = scaled(by: low)
        var rect = text.arranged(in: limit, options: options)
        // The height stays that of the text before shrinking.
        rect.size.height = options.contains(.usesLineFragmentOrigin)
            ? wrappedHeight(to: limit.width, options: options).height
            : arranged(in: limit, options: options).height
        return (rect, low)
    }
}
