// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation

internal extension Character {
    var isLineSeparator: Bool { isNewline }
    var isTrailingSpace: Bool { isWhitespace && !isNewline }
}

internal func lineFont(_ text: NSAttributedString) -> CTFont? {
    guard text.length > 0 else { return nil }
    return text.attribute(NSAttributedString.Key(kCTFontAttributeName), at: 0, effectiveRange: nil) as? CTFont
        ?? CTFontCreateWithName("Helvetica", 12, nil)
}

public class CTLine: Hashable {
    internal let text: String
    internal let font: CTFont?
    internal let range: CFRange
    internal let width: CGFloat
    internal let trailing: CGFloat
    internal let glyphCount: Int
    internal var ascent: CGFloat { font.map(CTFontGetAscent) ?? 0 }
    internal var descent: CGFloat { font.map(CTFontGetDescent) ?? 0 }
    internal var leading: CGFloat { font.map(CTFontGetLeading) ?? 0 }

    internal init(text: String, font: CTFont?, location: Int) {
        self.text = text
        self.font = font
        range = CFRangeMake(location, text.utf16.count)
        if let font {
            let visible = String(text.filter { !$0.isLineSeparator })
            let (advance, count) = font.measure(visible)
            width = advance
            glyphCount = count + text.filter { $0.isLineSeparator }.utf16.count
            let suffix = String(text.reversed().drop(while: { $0.isLineSeparator }).prefix(while: { $0.isTrailingSpace }).reversed())
            trailing = font.measure(suffix).0
        } else {
            width = 0
            trailing = 0
            glyphCount = 0
        }
    }

    public static func == (lhs: CTLine, rhs: CTLine) -> Bool {
        lhs.text == rhs.text && lhs.font == rhs.font && lhs.range.location == rhs.range.location
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}

public func CTLineCreateWithAttributedString(_ attrString: CFAttributedString) -> CTLine {
    CTLine(text: attrString.string, font: lineFont(attrString), location: 0)
}

public func CTLineGetTypographicBounds(
    _ line: CTLine, _ ascent: UnsafeMutablePointer<CGFloat>?,
    _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?
) -> Double {
    ascent?.pointee = line.ascent
    descent?.pointee = line.descent
    leading?.pointee = line.leading
    return Double(line.width)
}

public func CTLineGetTrailingWhitespaceWidth(_ line: CTLine) -> Double { Double(line.trailing) }
public func CTLineGetStringRange(_ line: CTLine) -> CFRange { line.range }
public func CTLineGetGlyphCount(_ line: CTLine) -> CFIndex { line.glyphCount }
