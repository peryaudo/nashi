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
    /// Whether, at the start of a line, it takes the glyph that stands for removed characters.
    var isStandingRemoved: Bool {
        isRemovedByShaping && unicodeScalars.first != "\u{200C}" && unicodeScalars.first != "\u{200D}"
    }
    var isRemovedByShaping: Bool {
        unicodeScalars.allSatisfy {
            $0.properties.isDefaultIgnorableCodePoint && !["\u{115F}", "\u{1160}", "\u{3164}", "\u{FFA0}"].contains($0)
        }
    }
}

private extension String {
    /// The joiners and non-joiners, each of which keeps a glyph that shaping removes.
    var joinerCount: Int { unicodeScalars.filter { $0 == "\u{200C}" || $0 == "\u{200D}" }.count }
}

// The first font of a string and the attributes of each of its UTF-16 units. `allowsFlat` takes a
// font whose matrix leaves neither a width nor a height.
internal func lineStyle(_ text: NSAttributedString, allowsFlat: Bool = false,
                        member: String) -> (font: CTFont?, paints: [TextPaint]) {
    guard text.length > 0 else { return (nil, []) }
    // A tab takes its stop instead of a glyph, so the faces are asked for a space in its place.
    let spaced = NSMutableAttributedString(attributedString: text)
    while case let tab = (spaced.string as NSString).range(of: "\t"), tab.location != NSNotFound {
        spaced.replaceCharacters(in: tab, with: " ")
    }
    var attributes = lineAttributes(spaced, allowsFlat: allowsFlat, member: member)
    let substituted = substitutePresentation(text.string, &attributes)
    // Tabs with the system font are not recorded.
    guard !(text.string.contains("\t") && attributes.contains { $0.font.isSystem }) else {
        nashiUnimplemented(member)
    }
    // Each stretch of one font has to have its glyphs.
    let string = spaced.string as NSString
    var start = 0
    for end in attributes.indices.map({ $0 + 1 })
    where end == attributes.count || attributes[end].font != attributes[start].font {
        let stretch = string.substring(with: NSRange(location: start, length: end - start))
        guard attributes[start].font.runs(stretch) != nil else { nashiUnimplemented(member) }
        start = end
    }
    var sources = runAttributes(text, attributes)
    for unit in substituted { sources[unit] = sources[unit].taking(attributes[unit].font) }
    return (attributes.first?.font, zip(attributes, sources).map { TextPaint(attributes: $0, source: $1) })
}

/// U+FE0F asks another font of a character that is no emoji: Helvetica. Answers the units that
/// took it. The system font cascades by itself, and an emoji asks for a font that is not here.
private func substitutePresentation(_ text: String, _ attributes: inout [LineAttributes]) -> [Int] {
    var units: [Int] = []
    var index = 0
    for character in text {
        let length = character.utf16.count
        let font = attributes[index].font
        if character.unicodeScalars.contains("\u{FE0F}"), !font.isSystem, !font.isHelvetica,
           character.unicodeScalars.first?.properties.isEmoji == false {
            var matrix = font.matrix
            let substitute = CTFontCreateWithName("Helvetica", font.size, &matrix)
            for unit in index..<index + length {
                attributes[unit].font = substitute
                units.append(unit)
            }
        }
        index += length
    }
    return units
}

public class CTLine: Hashable {
    internal let text: String
    internal let font: CTFont?
    internal let paints: [TextPaint]
    /// The attributes of every UTF-16 unit of the text.
    internal let attributes: [LineAttributes]
    internal let following: String
    internal let cuts: Bool
    internal private(set) var range: CFRange
    /// Where the pen starts, from the edge the tab stops are measured from.
    internal let tabOrigin: CGFloat
    /// The ascent and descent a frame's line height limits gave the line.
    internal var limitedMetrics: (ascent: CGFloat, descent: CGFloat)?
    /// The offsets of a right-to-left line of a frame, one for each index from its start to its end.
    internal var rightToLeftOffsets: [CGFloat]?
    internal var paragraph: HostParagraphStyle? { attributes.first?.paragraph }
    internal let width: CGFloat
    /// The width without trailing white space and without what tracking adds behind the last
    /// character before it.
    internal let visibleWidth: CGFloat
    /// The width a wrapped line is fitted by: without its trailing spaces, but with the kerning
    /// that the last glyph has with the first of them, and with the tracking that every character
    /// before them has.
    internal let fittingWidth: CGFloat
    internal let trailing: CGFloat
    internal let glyphCount: Int
    /// What a truncated or justified line is made of; nil for a line shaped from its text.
    internal let composition: LineComposition?

    /// The fonts the line's metrics come from, without the offsets of its text.
    internal var unshiftedFonts: [CTFont] {
        let drawn = composition?.fonts ?? []
        if !drawn.isEmpty { return drawn }
        return attributes.isEmpty ? font.map { [$0] } ?? [] : attributes.map { $0.font }
    }

    /// The line's metrics as a frame lays it out: those of its fonts, moved by their offsets.
    internal var ascent: CGFloat { metric(CTFontGetAscent) { $0 } }
    /// The ascent a frame spaces baselines by. A frame gives Helvetica a fifth of its height more.
    internal var layoutAscent: CGFloat {
        metric({ font in
            guard font.isHelvetica else { return CTFontGetAscent(font) }
            return CTFontGetAscent(font) + (CTFontGetAscent(font) + CTFontGetDescent(font)) / 5
        }, shift: { $0 })
    }
    internal var descent: CGFloat { metric(CTFontGetDescent) { -$0 } }
    internal var leading: CGFloat { metric(CTFontGetLeading) { _ in 0 } }

    private func metric(_ value: (CTFont) -> CGFloat, shift: (CGFloat) -> CGFloat) -> CGFloat {
        guard composition == nil, !attributes.isEmpty else { return unshiftedFonts.map(value).max() ?? 0 }
        var found: CGFloat?
        for attributes in attributes {
            var next = value(attributes.font)
            if attributes.baselineOffset != 0 { next = max(0, next + shift(attributes.baselineOffset)) }
            found = max(found ?? next, next)
        }
        return found ?? 0
    }

    /// Whether every unit has the line's font and nothing that spaces or moves its glyphs.
    internal var isPlain: Bool {
        attributes.allSatisfy {
            $0.font == font && $0.kern == nil && $0.tracking == nil && $0.ligatures == nil
                && $0.baselineOffset == 0 && [nil, 0].contains($0.superscript)
        }
    }

    /// What follows the line, in the font of its last unit: the caller gives the text alone.
    internal var followingRun: (text: String, font: CTFont)? {
        guard !following.isEmpty, let last = attributes.last else { return nil }
        return (following, last.font)
    }

    /// `following` is what comes after the line in its paragraph. A line that `cuts` a surrogate
    /// pair holds the replacement character for the half, which takes the missing glyph.
    internal init(text: String, font: CTFont?, paints: [TextPaint], location: Int,
                  following: String = "", cuts: Bool = false, tabOrigin: CGFloat = 0, member: String) {
        self.tabOrigin = tabOrigin
        self.text = text
        self.font = font
        self.paints = paints
        let attributes = paints.map { $0.attributes }
        self.attributes = attributes
        self.following = following
        self.cuts = cuts
        composition = nil
        range = CFRangeMake(location, text.utf16.count)
        guard let font, !attributes.isEmpty else {
            width = 0
            visibleWidth = 0
            fittingWidth = 0
            trailing = 0
            glyphCount = 0
            return
        }
        // The text without its separators, and where each of its characters lies in the line.
        var visible: [(character: Character, at: Int)] = []
        var index = 0
        for character in text {
            if !character.isLineSeparator { visible.append((character, index)) }
            index += character.utf16.count
        }
        let kept = visible.count - visible.reversed().prefix(while: { $0.character.isTrailingSpace }).count
        let tabbed = text.contains("\t")
        // Tabs and half a surrogate pair are measured in one font, without spacing or offsets.
        if tabbed || cuts {
            guard attributes.allSatisfy({
                $0.font == font && $0.kern == nil && $0.tracking == nil && $0.ligatures == nil
                    && $0.baselineOffset == 0 && [nil, 0].contains($0.superscript)
            }) else { nashiUnimplemented(member) }
            if tabbed {
                // No answer says where a cut pair leaves the tab stops.
                guard !cuts else { nashiUnimplemented(member) }
                // A tab's width depends on what follows it, so the line is laid out once.
                let glyphs = font.lineGlyphs(String(visible.map { $0.character }), following: following,
                                             style: attributes.first?.paragraph, tabOrigin: tabOrigin,
                                             member: member)
                let unspaced = visible[..<kept].reduce(0) { $0 + $1.character.utf16.count }
                width = glyphs.reduce(0) { $0 + $1.advance } * font.scale
                glyphCount = glyphs.count + text.joinerCount
                    + (visible.first?.character.isStandingRemoved == true ? 1 : 0)
                    + text.filter { $0.isLineSeparator }.utf16.count
                trailing = glyphs.filter { $0.cluster >= unspaced }.reduce(0) { $0 + $1.advance } * font.scale
                visibleWidth = width - trailing
                fittingWidth = visibleWidth
                return
            }
            func measure(_ part: String, following: String = "") -> (CGFloat, Int) {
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
            let (advance, count) = measure(String(visible.map { $0.character }), following: following)
            width = advance
            // Removed characters with no glyph before them to join count as one glyph.
            glyphCount = count + text.joinerCount + (visible.first?.character.isStandingRemoved == true ? 1 : 0)
                + text.filter { $0.isLineSeparator }.utf16.count
            let unspaced = String(visible[..<kept].map { $0.character })
            let spaces = String(visible[kept...].map { $0.character })
            let shown = spaces.isEmpty ? advance : measure(unspaced).0
            visibleWidth = shown
            // A tab behind the last glyph does not kern with it.
            if let space = spaces.first {
                fittingWidth = space == "\t" ? shown : measure(unspaced, following: String(space)).0
            } else {
                fittingWidth = advance
            }
            if spaces.isEmpty {
                trailing = 0
            } else {
                trailing = measure(spaces, following: following).0
            }
            return
        }
        func part(_ characters: ArraySlice<(character: Character, at: Int)>,
                  following: (text: String, font: CTFont)? = nil) -> CGFloat {
            let units = characters.flatMap { item in (0..<item.character.utf16.count).map { attributes[item.at + $0] } }
            let glyphs = shapeLine(String(characters.map { $0.character }), units, following: following, member: member)
            return penWidth(glyphs) * (units.first?.font.matrix.a ?? 1)
        }
        let after = following.isEmpty ? nil : attributes.last.map { (text: following, font: $0.font) }
        let glyphs = shapeLine(text, attributes, following: after, member: member)
        let matrix = attributes[0].font.matrix
        // A line of several fonts has none with a matrix other than the first one's.
        guard attributes.allSatisfy({ $0.font.matrix == matrix }) else { nashiUnimplemented(member) }
        width = penWidth(glyphs) * matrix.a
        // A joiner keeps a glyph, and removed characters with no glyph before them count as one.
        glyphCount = glyphs.count + text.joinerCount
            + (visible.first?.character.isStandingRemoved == true ? 1 : 0)
        let overhang = kept > 0 ? max(0, attributes[visible[kept - 1].at].tracking ?? 0) : 0
        // A frame lets hang only the tracking that every character before the white space has.
        let shared = max(0, visible[..<kept].map { attributes[$0.at].tracking ?? 0 }.min() ?? 0)
        // Of the separators only those at the end of the line are trailing white space.
        let ending = text.utf16.count - text.reversed().prefix(while: { $0.isLineSeparator })
            .reduce(0) { $0 + $1.utf16.count }
        let separators = max(0, penWidth(glyphs.filter { $0.face == nil && $0.cluster >= ending })) * matrix.a
        let measured: CGFloat
        if kept == visible.count {
            // The line as wrapped, without what separators take.
            measured = penWidth(glyphs.filter { $0.face != nil }) * matrix.a
            fittingWidth = measured - shared
            trailing = overhang + separators
        } else {
            let space = visible[kept]
            measured = part(visible[..<kept])
            fittingWidth = part(visible[..<kept], following: (String(space.character), attributes[space.at].font))
                - shared
            trailing = part(visible[kept...], following: after) + overhang + separators
        }
        visibleWidth = measured - overhang
    }

    internal init(of source: CTLine, composition: LineComposition, length: Int, width: CGFloat, trailing: CGFloat) {
        text = source.text
        font = source.font
        paints = source.paints
        attributes = source.attributes
        following = source.following
        cuts = source.cuts
        self.composition = composition
        tabOrigin = source.tabOrigin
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
        attributes = source.attributes
        following = source.following
        cuts = source.cuts
        composition = source.composition
        tabOrigin = source.tabOrigin
        limitedMetrics = source.limitedMetrics
        rightToLeftOffsets = source.rightToLeftOffsets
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

    /// Of a line with a font that has neither a width nor a height only the runs are recorded.
    internal func requireExtent(_ member: String) {
        guard attributes.allSatisfy({ !$0.font.isFlat }) else { nashiUnimplemented(member) }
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
    let (font, paints) = lineStyle(attrString, allowsFlat: true, member: member)
    // A right-to-left base direction is recorded in frames alone.
    guard paints.first?.attributes.paragraph?.baseWritingDirection != 1 else { nashiUnimplemented(member) }
    return CTLine(text: attrString.string, font: font, paints: paints, location: 0, member: member)
}

public func CTLineGetTypographicBounds(
    _ line: CTLine, _ ascent: UnsafeMutablePointer<CGFloat>?,
    _ descent: UnsafeMutablePointer<CGFloat>?, _ leading: UnsafeMutablePointer<CGFloat>?
) -> Double {
    let member = "CTLineGetTypographicBounds(_:_:_:_:)"
    line.requireExtent(member)
    // The bounds are those of the faces that serve the line (docs/spec/UIKit/system-font-fallback.md),
    // each moved by its baseline offset.
    var segments: [(font: CTFont, shift: CGFloat, text: String)] = []
    var index = 0
    for character in line.composition == nil && !line.attributes.isEmpty ? line.text : "" {
        let attributes = line.attributes[index]
        if segments.last?.font != attributes.font || segments.last?.shift != attributes.baselineOffset {
            segments.append((attributes.font, attributes.baselineOffset, ""))
        }
        // The missing glyph of a cut surrogate pair adds nothing to the face's bounds.
        if !character.isLineSeparator && character != "\t" && !(line.cuts && character == "\u{FFFD}") {
            segments[segments.count - 1].text.append(character)
        }
        index += character.utf16.count
    }
    var bounds: (ascent: CGFloat, descent: CGFloat, leading: CGFloat)?
    for segment in segments {
        let font = segment.font
        guard let runs = font.runs(segment.text) else { nashiUnimplemented(member) }
        let primary = (CTFontGetAscent(font), CTFontGetDescent(font), CTFontGetLeading(font))
        // A font matrix can negate the vertical metrics (U45).
        let sign: CGFloat = primary.0 < 0 ? -1 : 1
        let scale = { (face: FontFace) in sign * font.size / CGFloat(face.units) * font.matrix.d }
        let ascent = runs.map { font.ascender($0.face) * scale($0.face) }.max() ?? primary.0
        let descent = runs.map { -font.descender($0.face) * scale($0.face) }.max() ?? primary.1
        let leading = runs.map { font.leading($0.face) * scale($0.face) }.max() ?? primary.2
        let next = (ascent: ascent + segment.shift, descent: descent - segment.shift, leading: leading)
        bounds = bounds.map { (max($0.ascent, next.ascent), max($0.descent, next.descent),
                               max($0.leading, next.leading)) } ?? next
    }
    if let limited = line.limitedMetrics {
        // A maximum line height can leave a descent below zero.
        ascent?.pointee = limited.ascent
        descent?.pointee = limited.descent
        leading?.pointee = bounds?.leading ?? line.leading
        return Double(line.width)
    }
    // A truncated or justified line, and an empty one, have the metrics of their fonts.
    let found = bounds ?? (line.ascent, line.descent, line.leading)
    // A line reads no negative ascent or descent, though a font can (U45); the leading stays.
    ascent?.pointee = max(0, found.ascent)
    descent?.pointee = max(0, found.descent)
    leading?.pointee = found.leading
    return Double(line.width)
}

public func CTLineGetTrailingWhitespaceWidth(_ line: CTLine) -> Double {
    line.requireExtent("CTLineGetTrailingWhitespaceWidth(_:)")
    return Double(line.trailing)
}
public func CTLineGetStringRange(_ line: CTLine) -> CFRange { line.range }
public func CTLineGetGlyphCount(_ line: CTLine) -> CFIndex { line.glyphCount }
