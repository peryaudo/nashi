// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

internal extension Character {
    var isLineSeparator: Bool { isNewline }
    var isTrailingSpace: Bool { isWhitespace && !isNewline }
}

internal func lineFont(_ text: NSAttributedString, member: String) -> CTFont? {
    guard text.length > 0 else { return nil }
    let fontKey = NSAttributedString.Key(kCTFontAttributeName)
    var location = 0
    var selected: CTFont?
    while location < text.length {
        var range = NSRange(location: 0, length: 0)
        let attributes = text.attributes(at: location, effectiveRange: &range)
        guard attributes.count == 1, let font = attributes[fontKey] as? CTFont,
              selected == nil || selected == font,
              NSMaxRange(range) > location else {
            nashiUnimplemented(member)
        }
        selected = font
        location = NSMaxRange(range)
    }
    guard let selected, selected.face.supports(text.string, canonicalForms: {
        [$0.precomposedStringWithCanonicalMapping, $0.decomposedStringWithCanonicalMapping]
    }) else { nashiUnimplemented(member) }
    return selected
}

public class CTLine: Hashable {
    internal let text: String
    internal let font: CTFont?
    internal let range: CFRange
    internal let width: CGFloat
    internal let visibleWidth: CGFloat
    internal let trailing: CGFloat
    internal let glyphCount: Int
    internal var ascent: CGFloat { font.map(CTFontGetAscent) ?? 0 }
    internal var descent: CGFloat { font.map(CTFontGetDescent) ?? 0 }
    internal var leading: CGFloat { font.map(CTFontGetLeading) ?? 0 }

    /// `following` is what comes after the line in its paragraph.
    internal init(text: String, font: CTFont?, location: Int, following: String = "", member: String) {
        self.text = text
        self.font = font
        range = CFRangeMake(location, text.utf16.count)
        if let font {
            let visible = String(text.filter { !$0.isLineSeparator })
            let (advance, count) = font.measure(visible, following: following, member: member)
            width = advance
            glyphCount = count + text.filter { $0.isLineSeparator }.utf16.count
            let reversed = visible.reversed()
            let suffix = reversed.prefix(while: { $0.isTrailingSpace })
            visibleWidth = suffix.isEmpty ? width : font.measure(String(reversed.dropFirst(suffix.count).reversed()), member: member).0
            trailing = suffix.isEmpty ? 0
                : font.measure(String(suffix.reversed()), following: following, member: member).0
        } else {
            width = 0
            visibleWidth = 0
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
    let member = "CTLineCreateWithAttributedString(_:)"
    return CTLine(text: attrString.string, font: lineFont(attrString, member: member), location: 0, member: member)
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
