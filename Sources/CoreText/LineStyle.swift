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

    /// The points added after each character: tracking supersedes kern (D3).
    var spacing: CGFloat { tracking ?? kern ?? 0 }

    var asksForMoreThanAFont: Bool {
        spacing != 0 || baselineOffset != 0 || superscript != 0 || strokeWidth != 0 || underline != 0
    }
}

// Attributes that change what Core Text lays out or draws and that nothing here does.
private let unimplementedKeys: Set<String> = [
    "NSParagraphStyle", "NSWritingDirection", "NSAttachment", "CTLanguage", "CTRunDelegate",
]

/// The attributes of every UTF-16 unit of `text`.
internal func lineAttributes(_ text: NSAttributedString, member: String) -> [LineAttributes] {
    var units: [LineAttributes] = []
    var location = 0
    while location < text.length {
        var range = NSRange(location: 0, length: 0)
        let attributes = text.attributes(at: location, effectiveRange: &range)
        guard NSMaxRange(range) > location,
              !attributes.keys.contains(where: { unimplementedKeys.contains($0.rawValue) }) else {
            nashiUnimplemented(member)
        }
        let read = readAttributes(attributes, member: member)
        units += repeatElement(read, count: NSMaxRange(range) - location)
        location = NSMaxRange(range)
    }
    return units
}

private func readAttributes(_ attributes: [NSAttributedString.Key: Any], member: String) -> LineAttributes {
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
        if let object = given as? any TextColorProviding { return .color(object._nashiTextColor) }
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
    // Only a matrix that keeps the advances forward is measured, and none of the attributes
    // beyond the colors is observed with a matrix.
    guard result.font.hasMeasurableMatrix else { nashiUnimplemented(member) }
    guard result.font.hasIdentityMatrix || !result.asksForMoreThanAFont else { nashiUnimplemented(member) }
    return result
}

private func font(_ value: Any?, member: String) -> CTFont {
    guard let value else { return CTFontCreateWithName("Helvetica", 12, nil) }
    if let font = value as? CTFont { return font }
    guard let given = (value as? any TextFontProviding)?._nashiTextFont else { nashiUnimplemented(member) }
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
    let spacing: CGFloat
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

/// The glyphs of a line's text in the order of its characters, shaped as one wherever the font
/// stays equal. `attributes` has one element for each UTF-16 unit of `text`; `following` is the
/// character after the line, which the last glyph keeps its kerning with.
internal func shapeLine(_ text: String, _ attributes: [LineAttributes],
                        following: (text: String, font: CTFont)? = nil, member: String) -> [LineGlyph] {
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
    var spaced: Set<Int> = []
    var characterStarts: Set<Int> = []
    var at = 0
    for character in text {
        characterStarts.insert(at)
        at += character.utf16.count
    }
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
            for shaped in run.face.shape(run.text, following: joins ? next?.text ?? "" : "",
                                         features: features(run.text, asked), member: member) {
                let cluster = indexes[start + shaped.cluster]
                let takesSpacing = characterStarts.contains(cluster) && spaced.insert(cluster).inserted
                glyphs.append(LineGlyph(
                    cluster: cluster, glyph: shaped.glyph, face: run.face, units: shaped.advance, scale: scale,
                    spacing: takesSpacing ? attributes[cluster].spacing : 0,
                    adjustment: shaped.adjustment, offset: shaped.offset))
            }
            start += length
        }
    }
    for separator in separators {
        let glyph = LineGlyph(cluster: separator, glyph: 0, face: nil, units: 0, scale: 0,
                              spacing: attributes[separator].spacing, adjustment: 0, offset: .zero)
        glyphs.insert(glyph, at: glyphs.firstIndex { $0.cluster > separator } ?? glyphs.count)
    }
    return glyphs
}
