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
    internal let cuts: Bool
    internal private(set) var range: CFRange
    internal let width: CGFloat
    internal let visibleWidth: CGFloat
    /// The width a wrapped line is fitted by: without its trailing spaces, but with the kerning
    /// that the last glyph has with the first of them.
    internal let fittingWidth: CGFloat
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

    /// `following` is what comes after the line in its paragraph. A line that `cuts` a surrogate
    /// pair holds the replacement character for the half, which takes the missing glyph.
    internal init(text: String, font: CTFont?, paints: [TextPaint], location: Int,
                  following: String = "", cuts: Bool = false, member: String) {
        self.text = text
        self.font = font
        self.paints = paints
        self.following = following
        self.cuts = cuts
        composition = nil
        range = CFRangeMake(location, text.utf16.count)
        if let font {
            let visible = String(text.filter { !$0.isLineSeparator })
            func measure(_ part: String, following: String = "") -> (CGFloat, Int) {
                if part.contains("\t") {
                    // No answer says where a cut pair leaves the tab stops.
                    guard !cuts else { nashiUnimplemented(member) }
                    let glyphs = font.lineGlyphs(part, following: following, member: member)
                    return (glyphs.reduce(0) { $0 + $1.advance } * font.scale, glyphs.count)
                }
                guard cuts else { return font.measure(part, following: following, member: member) }
                let pieces = part.split(separator: "\u{FFFD}", omittingEmptySubsequences: false)
                var total = (CGFloat(pieces.count - 1) * font.missingAdvance, pieces.count - 1)
                for (index, piece) in pieces.enumerated() where !piece.isEmpty {
                    let (width, count) = font.measure(String(piece),
                        following: index == pieces.count - 1 ? following : "", member: member)
                    total = (total.0 + width, total.1 + count)
                }
                return total
            }
            let (advance, count) = measure(visible, following: following)
            width = advance
            // Removed characters with no glyph before them to join count as one glyph.
            glyphCount = count + (visible.first?.isRemovedByShaping == true ? 1 : 0)
                + text.filter { $0.isLineSeparator }.utf16.count
            let reversed = visible.reversed()
            let suffix = reversed.prefix(while: { $0.isTrailingSpace })
            let unspaced = String(reversed.dropFirst(suffix.count).reversed())
            let shown = suffix.isEmpty ? width : measure(unspaced).0
            visibleWidth = shown
            // A tab behind the last glyph does not kern with it.
            fittingWidth = suffix.last.map { $0 == "\t" ? shown : measure(unspaced, following: String($0)).0 } ?? width
            if suffix.isEmpty {
                trailing = 0
            } else if visible.contains("\t") {
                // A tab's width depends on where it stands, so it is not measured by itself.
                trailing = width - shown
            } else {
                trailing = measure(String(suffix.reversed()), following: following).0
            }
        } else {
            width = 0
            visibleWidth = 0
            fittingWidth = 0
            trailing = 0
            glyphCount = 0
        }
    }

    internal init(of source: CTLine, composition: LineComposition, length: Int, width: CGFloat, trailing: CGFloat) {
        text = source.text
        font = source.font
        paints = source.paints
        following = source.following
        cuts = source.cuts
        self.composition = composition
        range = CFRangeMake(source.range.location, length)
        self.width = width
        self.trailing = trailing
        visibleWidth = width - trailing
        fittingWidth = width - trailing
        glyphCount = composition.glyphCount
    }

    internal init(copying source: CTLine) {
        text = source.text
        font = source.font
        paints = source.paints
        following = source.following
        cuts = source.cuts
        composition = source.composition
        range = source.range
        width = source.width
        trailing = source.trailing
        visibleWidth = source.visibleWidth
        fittingWidth = source.fittingWidth
        glyphCount = source.glyphCount
    }

    /// This line, which only its caller holds, at another string location.
    internal func moved(to location: Int) -> CTLine {
        range.location = location
        return self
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
        // The missing glyph of a cut surrogate pair adds nothing to the face's bounds.
        let shown = line.text.filter { !$0.isLineSeparator && $0 != "\t" && !(line.cuts && $0 == "\u{FFFD}") }
        guard let runs = font.runs(String(shown)) else {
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
