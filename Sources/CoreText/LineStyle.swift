// SPDX-License-Identifier: Apache-2.0

// The attributes a line obeys and the shaping they ask for: docs/spec/CoreText/StringAttributes.md.
import CoreGraphics
import Foundation
internal import NashiFontBackend
internal import NashiRuntime

/// The value of a color attribute. `other` is a value that is no color.
internal enum TextColor: Equatable {
    case color(CGColor)
    case other
}

/// What the attributes of one UTF-16 unit ask of a line.
internal struct LineAttributes: Equatable {
    var font: CTFont
    var kern: CGFloat?
    var tracking: CGFloat?
    var ligatures: Int?
    var baselineOffset: CGFloat = 0
    /// 1 for superscript, -1 for subscript.
    var superscript = 0
    var foreground: TextColor?
    /// Whether the foreground color was given under Core Text's key and not UIKit's.
    var hasCoreTextForeground = false
    var fromContext: Bool?
    var strokeWidth: CGFloat = 0
    var strokeColor: TextColor?
    var underline: Int32 = 0
    var underlineColor: TextColor?
    var paragraph: HostParagraphStyle?

    /// The points added after each character: tracking supersedes kern (D3).
    var spacing: CGFloat { tracking ?? kern ?? 0 }

    var asksForMoreThanAFont: Bool {
        spacing != 0 || baselineOffset != 0 || superscript != 0 || strokeWidth != 0 || underline != 0
    }
}

// Attributes that change what Core Text lays out or draws and that nothing here does.
private let unimplementedKeys: Set<String> = [
    "NSWritingDirection", "NSAttachment", "NSLanguage", "CTLanguage", "CTRunDelegate",
    "CTVerticalForms", "CTHorizontalInVerticalForms", "NSGlyphInfo", "CTGlyphInfo", "CTCharacterShape",
    "CTRubyAnnotation", "CTBaselineClass", "CTBaselineInfo", "CTBaselineReferenceInfo", "CTBackgroundColor",
    "CTAdaptiveImageProvider",
]

/// The attributes of every UTF-16 unit of `text`.
internal func lineAttributes(_ text: NSAttributedString, allowsFlat: Bool = false,
                             member: String) -> [LineAttributes] {
    var units: [LineAttributes] = []
    var location = 0
    while location < text.length {
        var range = NSRange(location: 0, length: 0)
        let attributes = text.attributes(at: location, effectiveRange: &range)
        guard NSMaxRange(range) > location,
              !attributes.keys.contains(where: { unimplementedKeys.contains($0.rawValue) }) else {
            nashiUnimplemented(member)
        }
        let read = readAttributes(attributes, allowsFlat: allowsFlat, member: member)
        units += repeatElement(read, count: NSMaxRange(range) - location)
        location = NSMaxRange(range)
    }
    return units
}

private func readAttributes(_ attributes: [NSAttributedString.Key: Any], allowsFlat: Bool,
                            member: String) -> LineAttributes {
    func value(_ name: CFString) -> Any? { attributes[NSAttributedString.Key(name)] }
    // Numbers of any type and text that spells one; a value of another kind is ignored (U2).
    func number(_ given: Any?) -> CGFloat? {
        let read: Double
        if let given = given as? NSNumber {
            read = given.doubleValue
        } else if let given = given as? CGFloat {
            read = Double(given)
        } else if let given = given as? String {
            read = NSString(string: given).doubleValue
        } else {
            return nil
        }
        guard read.isFinite else { nashiUnimplemented(member) }
        return CGFloat(read)
    }
    func color(_ given: Any?) -> TextColor? {
        guard let given else { return nil }
        if let color = given as? CGColor { return .color(color) }
        if let color = HostTextObjects.color?(given) as? CGColor {
            return .color(color)
        }
        return .other
    }

    var result = LineAttributes(font: font(value(kCTFontAttributeName), member: member))
    result.kern = number(value(kCTKernAttributeName))
    result.tracking = number(value(kCTTrackingAttributeName))
    result.ligatures = number(value(kCTLigatureAttributeName)).map { Int(exactly: $0.rounded(.towardZero)) ?? 2 }
    result.baselineOffset = number(value(kCTBaselineOffsetAttributeName))
        ?? number(value("NSBaselineOffset")) ?? 0
    let superscript = number(value(kCTSuperscriptAttributeName)) ?? 0
    result.superscript = superscript >= 1 ? 1 : superscript <= -1 ? -1 : 0
    if let given = color(value(kCTForegroundColorAttributeName)) {
        result.foreground = given
        result.hasCoreTextForeground = true
    } else {
        result.foreground = color(value("NSColor"))
    }
    if let given = value(kCTForegroundColorFromContextAttributeName) {
        guard let flag = number(given) else { nashiUnimplemented(member) }
        result.fromContext = flag != 0
    }
    result.strokeWidth = number(value(kCTStrokeWidthAttributeName)) ?? 0
    result.strokeColor = color(value(kCTStrokeColorAttributeName)) ?? color(value("NSStrokeColor"))
    if let style = number(value(kCTUnderlineStyleAttributeName)) {
        guard let exact = Int32(exactly: style.rounded(.towardZero)) else { nashiUnimplemented(member) }
        result.underline = exact
    }
    result.underlineColor = color(value(kCTUnderlineColorAttributeName)) ?? color(value("NSUnderlineColor"))
    if let given = value(kCTParagraphStyleAttributeName) {
        guard let style = (given as? CTParagraphStyle)?.settings ?? HostTextObjects.paragraphStyle?(given) else {
            nashiUnimplemented(member)
        }
        result.paragraph = style
    }
    // Only a matrix that keeps the advances forward is measured, and none of the attributes
    // beyond the colors is observed with a matrix.
    guard result.font.hasMeasurableMatrix || allowsFlat && result.font.isFlat else { nashiUnimplemented(member) }
    guard result.font.hasIdentityMatrix || !result.asksForMoreThanAFont else { nashiUnimplemented(member) }
    return result
}

private func font(_ value: Any?, member: String) -> CTFont {
    guard let value else { return CTFontCreateWithName("Helvetica", 12, nil) }
    if let font = value as? CTFont { return font }
    guard let given = HostTextObjects.font?(value) else { nashiUnimplemented(member) }
    return CTFont(face: given.face, size: given.size, matrix: .identity)
}

/// One glyph of a line, or a line separator, which has no glyph.
internal struct LineGlyph {
    /// The UTF-16 unit of the line's text whose attributes it takes.
    var cluster: Int
    let glyph: UInt32
    let face: FontFace?
    /// The shaped advance in font units, and the points of one unit.
    let units: CGFloat
    let scale: CGFloat
    /// The points that kern or tracking add to the advance.
    var spacing: CGFloat
    /// What pair kerning added to the advance, in font units.
    let adjustment: CGFloat
    /// The shaper's offset in font units.
    let offset: CGPoint
}

/// The pen along a line. Advances of one scale are added in font units and scaled once.
internal struct Pen {
    private var base: CGFloat = 0
    private var units: CGFloat = 0
    private var scale: CGFloat = 0
    var x: CGFloat { base + units * scale }

    mutating func advance(_ glyph: LineGlyph) {
        if glyph.scale != scale, glyph.face != nil {
            base = x
            units = 0
            scale = glyph.scale
        }
        units += glyph.units
        base += glyph.spacing
    }
}

internal func penWidth(_ glyphs: [LineGlyph]) -> CGFloat {
    var pen = Pen()
    for glyph in glyphs { pen.advance(glyph) }
    return pen.x
}

private func features(_ text: String, _ attributes: [LineAttributes]) -> [ShapingFeature] {
    var found: [String: [(value: UInt32, range: Range<Int>)]] = [:]
    var unit = 0
    for character in text {
        let length = character.utf16.count
        let asked = attributes[unit]
        var settings: [(String, UInt32)] = []
        // A kern of zero turns pair kerning off (D2).
        if asked.kern == 0 { settings.append(("kern", 0)) }
        // Tracking turns off the ligatures a script can do without, unless ligatures are asked for (D3).
        if asked.ligatures.map({ $0 <= 0 }) ?? (asked.tracking.map({ $0 != 0 }) ?? false) {
            settings += ["liga", "clig", "dlig", "hlig"].map { ($0, 0) }
        }
        if asked.superscript != 0 { settings.append((asked.superscript > 0 ? "sups" : "subs", 1)) }
        for (tag, value) in settings {
            if let last = found[tag]?.last, last.value == value, last.range.upperBound == unit {
                found[tag]![found[tag]!.count - 1].range = last.range.lowerBound..<unit + length
            } else {
                found[tag, default: []].append((value, unit..<unit + length))
            }
        }
        unit += length
    }
    return found.sorted { $0.key < $1.key }.flatMap { tag, ranges in
        ranges.map { ShapingFeature(tag: tag, value: $0.value, range: $0.range) }
    }
}

/// The text with Helvetica's "fi" and "fl" ligatures, which the substitute face holds as one
/// character each and forms under no feature, and the unit of `text` that each unit of the result stands at.
private func ligatured(_ text: String, _ attributes: [LineAttributes]) -> (String, [Int]) {
    let units = Array(text.utf16)
    var result: [UInt16] = []
    var places: [Int] = []
    var index = 0
    while index < units.count {
        let asked = attributes[index]
        // Tracking and a ligature setting of 0 leave the two apart, as they do any ligature.
        let next = index + 1 < units.count && units[index] == 0x66 ? units[index + 1] : 0
        let ligature: UInt16? = next == 0x69 ? 0xFB01 : next == 0x6C ? 0xFB02 : nil
        let joins = ligature != nil && attributes[index + 1] == asked
            && asked.ligatures.map({ $0 > 0 }) ?? ((asked.tracking ?? 0) == 0)
        result.append(joins ? ligature! : units[index])
        places.append(index)
        index += joins ? 2 : 1
    }
    return (String(decoding: result, as: UTF16.self), places)
}

/// Gives each glyph the points that kern and tracking add behind it. They follow a cluster's last
/// glyph; where the characters of a cluster ask for different amounts, each stretch of them has
/// its own behind its glyph.
private func space(_ glyphs: inout [LineGlyph], _ text: String, _ attributes: [LineAttributes], member: String) {
    // The units of the text that have a glyph or are part of one.
    var ends = Set(glyphs.map { $0.cluster })
    var units: [Int: UnicodeScalar] = [:]
    var index = 0
    for scalar in text.unicodeScalars {
        if !Character(scalar).isLineSeparator { units[index] = scalar }
        index += scalar.utf16.count
    }
    ends.insert(index)
    let starts = ends.sorted()
    var place = 0
    while place < glyphs.count {
        let cluster = glyphs[place].cluster
        var last = place
        while last + 1 < glyphs.count, glyphs[last + 1].cluster == cluster { last += 1 }
        let next = starts.first { $0 > cluster } ?? index
        let characters = (cluster..<next).filter { units[$0] != nil }
        let spacings = characters.map { attributes[$0].spacing }
        if let spacing = spacings.first, spacings.allSatisfy({ $0 == spacing }) {
            glyphs[last].spacing = spacing
        } else if !spacings.isEmpty {
            // Which glyph a character has is known only where each has one.
            guard spacings.count == last - place + 1 else { nashiUnimplemented(member) }
            for (offset, spacing) in spacings.enumerated()
            where offset == spacings.count - 1 || spacings[offset + 1] != spacing {
                glyphs[place + offset].spacing = spacing
            }
        }
        place = last + 1
    }
}

/// The glyphs of a line's text in the order of its characters, shaped as one wherever the font
/// stays equal. `attributes` has one element for each UTF-16 unit of `text`; `following` is the
/// character after the line, which the last glyph keeps its kerning with.
internal func shapeLine(_ text: String, _ attributes: [LineAttributes],
                        following: (text: String, font: CTFont)? = nil, rightToLeft: Bool? = nil,
                        member: String) -> [LineGlyph] {
    // The text without its line separators. Shaping counts a glyph behind removed characters
    // from the first of them, which takes the index of that glyph's character.
    var visible: [(character: Character, font: CTFont)] = []
    var indexes: [Int] = []
    var separators: [Int] = []
    var index = 0
    var removed = 0
    for character in text {
        let length = character.utf16.count
        if character.isLineSeparator {
            separators += index..<index + length
        } else {
            visible.append((character, attributes[index].font))
            if character.isRemovedByShaping {
                removed += length
            } else {
                for place in indexes.indices.suffix(removed) { indexes[place] = index }
                removed = 0
            }
            indexes.append(contentsOf: index..<index + length)
        }
        index += length
    }
    var segments: [(font: CTFont, text: String)] = []
    for (character, font) in visible {
        if segments.last?.font == font {
            segments[segments.count - 1].text.append(character)
        } else {
            segments.append((font, String(character)))
        }
    }
    var glyphs: [LineGlyph] = []
    var start = 0
    for (place, segment) in segments.enumerated() {
        guard let runs = segment.font.runs(segment.text) else { nashiUnimplemented(member) }
        // What follows is context for the last face's run only, as far as the same face draws it.
        let next = place == segments.count - 1 && following?.font == segment.font
            ? following.flatMap { segment.font.runs($0.text)?.first } : nil
        for (number, run) in runs.enumerated() {
            let joins = number == runs.count - 1 && next?.face.postScript == run.face.postScript
            let length = run.text.utf16.count
            let asked = (start..<start + length).map { attributes[indexes[min($0, indexes.count - 1)]] }
            let scale = segment.font.size / CGFloat(run.face.units)
            // The text as shaped, and where each of its units lies in the run.
            var text = run.text
            var places = Array(0..<length)
            if segment.font.isHelvetica { (text, places) = ligatured(run.text, asked) }
            let settings = features(text, places.map { asked[$0] })
            for shaped in run.face.shape(text, following: joins ? next?.text ?? "" : "",
                                         features: settings, rightToLeft: rightToLeft, member: member) {
                glyphs.append(LineGlyph(
                    cluster: indexes[start + places[shaped.cluster]], glyph: shaped.glyph, face: run.face,
                    units: shaped.advance, scale: scale, spacing: 0, adjustment: shaped.adjustment,
                    offset: shaped.offset))
            }
            start += length
        }
    }
    space(&glyphs, text, attributes, member: member)
    for separator in separators {
        let glyph = LineGlyph(cluster: separator, glyph: 0, face: nil, units: 0, scale: 0,
                              spacing: attributes[separator].spacing, adjustment: 0, offset: .zero)
        glyphs.insert(glyph, at: glyphs.firstIndex { $0.cluster > separator } ?? glyphs.count)
    }
    return glyphs
}
