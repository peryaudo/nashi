// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation

public class CTFramesetter: Hashable {
    internal let text: NSAttributedString

    internal init(_ text: NSAttributedString) {
        self.text = NSAttributedString(attributedString: text)
    }

    public static func == (lhs: CTFramesetter, rhs: CTFramesetter) -> Bool { lhs === rhs }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }

    internal func layout(_ requested: CFRange, width: CGFloat, height: CGFloat) -> CTFrame {
        precondition(requested.location >= 0 && requested.location <= text.length && requested.length >= 0)
        let length = requested.length == 0 ? text.length - requested.location : requested.length
        precondition(length <= text.length - requested.location)
        let range = CFRangeMake(requested.location, length)
        let substring = text.attributedSubstring(from: NSRange(location: range.location, length: range.length))
        guard let font = lineFont(substring), width > 0, height > 0 else {
            return CTFrame(range: range, lines: [], origins: [])
        }
        let chars = Array(substring.string)
        let ascent = CTFontGetAscent(font).rounded()
        let descent = CTFontGetDescent(font)
        let step = (CTFontGetAscent(font) + descent + CTFontGetLeading(font)).rounded()
        var lines: [CTLine] = []
        var origins: [CGPoint] = []
        var start = 0
        var location = range.location
        while start < chars.count {
            let offset = ascent + CGFloat(lines.count) * step
            guard offset + descent <= height else { break }
            var end = start
            var opportunity = start
            while end < chars.count {
                let char = chars[end]
                if char.isLineSeparator {
                    end += 1
                    break
                }
                let candidate = String(chars[start...end])
                let line = CTLine(text: candidate, font: font, location: location)
                if line.width - line.trailing > width {
                    if opportunity > start { end = opportunity }
                    if end == start { end += 1 }
                    break
                }
                end += 1
                if (char.isTrailingSpace && char != "\u{00A0}") || char == "-" || char == "/" || char == "\u{200B}" || char == "\u{00AD}" {
                    opportunity = end
                }
            }
            let line = CTLine(text: String(chars[start..<end]), font: font, location: location)
            lines.append(line)
            origins.append(CGPoint(x: 0, y: height - offset))
            location += line.range.length
            start = end
        }
        return CTFrame(range: range, lines: lines, origins: origins)
    }
}

public func CTFramesetterCreateWithAttributedString(_ attrString: CFAttributedString) -> CTFramesetter {
    CTFramesetter(attrString)
}

public func CTFramesetterSuggestFrameSizeWithConstraints(
    _ framesetter: CTFramesetter, _ stringRange: CFRange, _ frameAttributes: CFDictionary?,
    _ constraints: CGSize, _ fitRange: UnsafeMutablePointer<CFRange>?
) -> CGSize {
    let frame = framesetter.layout(stringRange,
        width: constraints.width == 0 ? .greatestFiniteMagnitude : constraints.width,
        height: constraints.height == 0 ? .greatestFiniteMagnitude : constraints.height)
    fitRange?.pointee = frame.visible
    guard let first = frame.lines.first, let last = frame.lines.last else { return .zero }
    let width = frame.lines.map { $0.width - $0.trailing }.max() ?? 0
    let step = (first.ascent + first.descent + first.leading).rounded()
    return CGSize(width: width.rounded(.up),
        height: (first.ascent.rounded() + CGFloat(frame.lines.count - 1) * step + last.descent).rounded(.up))
}

public func CTFramesetterCreateFrame(
    _ framesetter: CTFramesetter, _ stringRange: CFRange, _ path: CGPath, _ frameAttributes: CFDictionary?
) -> CTFrame {
    let bounds = path.boundingBox
    return framesetter.layout(stringRange, width: bounds.width, height: bounds.height)
}

public class CTFrame: Hashable {
    internal let range: CFRange
    internal let lines: [CTLine]
    internal let origins: [CGPoint]
    internal var visible: CFRange {
        CFRangeMake(range.location, lines.reduce(0) { $0 + $1.range.length })
    }

    internal init(range: CFRange, lines: [CTLine], origins: [CGPoint]) {
        self.range = range
        self.lines = lines
        self.origins = origins
    }

    public static func == (lhs: CTFrame, rhs: CTFrame) -> Bool {
        lhs.range.location == rhs.range.location && lhs.range.length == rhs.range.length &&
        lhs.lines == rhs.lines && lhs.origins == rhs.origins
    }
    public func hash(into hasher: inout Hasher) { hasher.combine(ObjectIdentifier(self)) }
}

public func CTFrameGetLines(_ frame: CTFrame) -> CFArray { frame.lines as NSArray }
public func CTFrameGetLineOrigins(_ frame: CTFrame, _ range: CFRange, _ origins: UnsafeMutablePointer<CGPoint>) {
    let count = range.length == 0 ? frame.lines.count - range.location : range.length
    for index in 0..<count {
        origins[index] = frame.origins[range.location + index]
    }
}
public func CTFrameGetStringRange(_ frame: CTFrame) -> CFRange { frame.range }
public func CTFrameGetVisibleStringRange(_ frame: CTFrame) -> CFRange { frame.visible }
