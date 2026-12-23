// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import NashiFontBackend

internal extension Character {
    var isLineSeparator: Bool { isNewline }
    var isTrailingSpace: Bool { isWhitespace && !isNewline }
    /// Whether shaping removes the whole character. It keeps the Hangul fillers, which are
    /// default ignorable too.
    var isRemovedByShaping: Bool {
        unicodeScalars.allSatisfy {
            $0.properties.isDefaultIgnorableCodePoint && !["\u{115F}", "\u{1160}", "\u{3164}", "\u{FFA0}"].contains($0)
        }
    }
}

internal extension CTFont {
    /// The glyphs of a line's visible text. A tab takes the pen to the next of the default tab
    /// stops, twelve of them 28 points apart; past the last one it has no width.
    func lineGlyphs(_ text: String, following: String = "", member: String) -> [ShapedGlyph] {
        guard text.contains("\t") else { return face.shape(text, following: following, member: member) }
        guard hasIdentityMatrix, let space = face.shape(" ", member: member).first else { nashiUnimplemented(member) }
        var glyphs: [ShapedGlyph] = []
        var pen: CGFloat = 0
        var offset = 0
        let parts = text.split(separator: "\t", omittingEmptySubsequences: false)
        for (number, part) in parts.enumerated() {
            if number > 0 {
                let next = (floor(pen / 28) + 1) * 28
                let stop = next <= 12 * 28 ? next : pen
                glyphs.append(ShapedGlyph(glyph: space.glyph, cluster: offset, advance: (stop - pen) / scale,
                                          adjustment: 0, offset: .zero))
                pen = stop
                offset += 1
            }
            let after = number == parts.count - 1 ? following : ""
            for var glyph in face.shape(String(part), following: after, member: member) {
                glyph.cluster += offset
                pen += glyph.advance * scale
                glyphs.append(glyph)
            }
            offset += part.utf16.count
        }
        return glyphs
    }
}

// The one font of a string and the paint of each of its UTF-16 units.
internal func lineStyle(_ text: NSAttributedString, member: String) -> (font: CTFont?, paints: [TextPaint]) {
    guard text.length > 0 else { return (nil, []) }
    let fontKey = NSAttributedString.Key(kCTFontAttributeName)
    let colorKey = NSAttributedString.Key(kCTForegroundColorAttributeName)
    let contextKey = NSAttributedString.Key(kCTForegroundColorFromContextAttributeName)
    var location = 0
    var selected: CTFont?
    var paints: [TextPaint] = []
    while location < text.length {
        var range = NSRange(location: 0, length: 0)
        let attributes = text.attributes(at: location, effectiveRange: &range)
        guard attributes.keys.allSatisfy({ [fontKey, colorKey, contextKey].contains($0) }),
              let font = attributes[fontKey] as? CTFont,
              selected == nil || selected == font,
              NSMaxRange(range) > location else {
            nashiUnimplemented(member)
        }
        var color: CGColor?
        if let value = attributes[colorKey] {
            guard let given = value as? CGColor else { nashiUnimplemented(member) }
            color = given
        }
        var fromContext: Bool?
        if let value = attributes[contextKey] {
            guard let flag = value as? Bool else { nashiUnimplemented(member) }
            fromContext = flag
        }
        paints += repeatElement(TextPaint(color: color, fromContext: fromContext),
                                count: NSMaxRange(range) - location)
        selected = font
        location = NSMaxRange(range)
    }
    // Tabs with the system font are not recorded.
    guard let selected, selected.hasMeasurableMatrix, !(selected.isSystem && text.string.contains("\t")),
          selected.runs(text.string.replacingOccurrences(of: "\t", with: "")) != nil else { nashiUnimplemented(member) }
    return (selected, paints)
}

public class CTLine: Hashable {
    internal let text: String
    internal let font: CTFont?
    internal let paints: [TextPaint]
    internal let following: String
    internal let range: CFRange
    internal let width: CGFloat
    internal let visibleWidth: CGFloat
    internal let trailing: CGFloat
    internal let glyphCount: Int
    /// What a truncated or justified line is made of; nil for a line shaped from its text.
    internal let composition: LineComposition?
    internal var ascent: CGFloat { fonts.map(CTFontGetAscent).max() ?? 0 }
    internal var descent: CGFloat { fonts.map(CTFontGetDescent).max() ?? 0 }
    internal var leading: CGFloat { fonts.map(CTFontGetLeading).max() ?? 0 }
    private var fonts: [CTFont] {
        let drawn = composition?.fonts ?? []
        return drawn.isEmpty ? font.map { [$0] } ?? [] : drawn
    }

    /// `following` is what comes after the line in its paragraph.
    internal init(text: String, font: CTFont?, paints: [TextPaint], location: Int,
                  following: String = "", member: String) {
        self.text = text
        self.font = font
        self.paints = paints
        self.following = following
        composition = nil
        range = CFRangeMake(location, text.utf16.count)
        if let font {
            let visible = String(text.filter { !$0.isLineSeparator })
            let advance: CGFloat, count: Int
            if visible.contains("\t") {
                let glyphs = font.lineGlyphs(visible, following: following, member: member)
                (advance, count) = (glyphs.reduce(0) { $0 + $1.advance } * font.scale, glyphs.count)
            } else {
                (advance, count) = font.measure(visible, following: following, member: member)
            }
            width = advance
            // Removed characters with no glyph before them to join count as one glyph.
            glyphCount = count + (visible.first?.isRemovedByShaping == true ? 1 : 0)
                + text.filter { $0.isLineSeparator }.utf16.count
            let reversed = visible.reversed()
            let suffix = reversed.prefix(while: { $0.isTrailingSpace })
            let shown = String(reversed.dropFirst(suffix.count).reversed())
            if suffix.isEmpty {
                visibleWidth = width
                trailing = 0
            } else if visible.contains("\t") {
                // A tab's width depends on where it stands, so it is not measured by itself.
                visibleWidth = font.lineGlyphs(shown, member: member).reduce(0) { $0 + $1.advance } * font.scale
                trailing = width - visibleWidth
            } else {
                visibleWidth = font.measure(shown, member: member).0
                trailing = font.measure(String(suffix.reversed()), following: following, member: member).0
            }
        } else {
            width = 0
            visibleWidth = 0
            trailing = 0
            glyphCount = 0
        }
    }

    internal init(of source: CTLine, composition: LineComposition, length: Int, width: CGFloat, trailing: CGFloat) {
        text = source.text
        font = source.font
        paints = source.paints
        following = source.following
        self.composition = composition
        range = CFRangeMake(source.range.location, length)
        self.width = width
        self.trailing = trailing
        visibleWidth = width - trailing
        glyphCount = composition.glyphCount
    }

    internal init(copying source: CTLine) {
        text = source.text
        font = source.font
        paints = source.paints
        following = source.following
        composition = source.composition
        range = source.range
        width = source.width
        trailing = source.trailing
        visibleWidth = source.visibleWidth
        glyphCount = source.glyphCount
    }

    public static func == (lhs: CTLine, rhs: CTLine) -> Bool {
        lhs.text == rhs.text && lhs.font == rhs.font && lhs.paints == rhs.paints &&
            lhs.range.location == rhs.range.location && lhs.composition === rhs.composition
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(ObjectIdentifier(self))
    }
}

public func CTLineCreateWithAttributedString(_ attrString: CFAttributedString) -> CTLine {
    let member = "CTLineCreateWithAttributedString(_:)"
    let style = lineStyle(attrString, member: member)
    return CTLine(text: attrString.string, font: style.font, paints: style.paints, location: 0, member: member)
}

public func CTLineGetTypographicBounds(
    _ line: CTLine, _ ascent: UnsafeMutablePointer<CGFloat>?,
    _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?
) -> Double {
    // The bounds are those of the faces that serve the line (docs/spec/UIKit/system-font-fallback.md).
    var bounds = (ascent: line.ascent, descent: line.descent, leading: line.leading)
    if line.composition == nil, let font = line.font {
        guard let runs = font.runs(String(line.text.filter { !$0.isLineSeparator && $0 != "\t" })) else {
            nashiUnimplemented("CTLineGetTypographicBounds(_:_:_:_:)")
        }
        // A font matrix can negate the vertical metrics (U45).
        let sign: CGFloat = line.ascent < 0 ? -1 : 1
        let scale = { (face: FontFace) in sign * font.size / CGFloat(face.units) * font.matrix.d }
        bounds = (runs.map { $0.face.ascender * scale($0.face) }.max() ?? bounds.ascent,
                  runs.map { -$0.face.descender * scale($0.face) }.max() ?? bounds.descent,
                  runs.map { $0.face.leading * scale($0.face) }.max() ?? bounds.leading)
    }
    // A line reads no negative ascent or descent, though a font can (U45); the leading stays.
    ascent?.pointee = max(0, bounds.ascent)
    descent?.pointee = max(0, bounds.descent)
    leading?.pointee = bounds.leading
    return Double(line.width)
}

public func CTLineGetTrailingWhitespaceWidth(_ line: CTLine) -> Double { Double(line.trailing) }
public func CTLineGetStringRange(_ line: CTLine) -> CFRange { line.range }
public func CTLineGetGlyphCount(_ line: CTLine) -> CFIndex { line.glyphCount }
