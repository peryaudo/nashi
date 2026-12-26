// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Glibc
internal import Synchronization
internal import NashiRuntime
internal import CNashiHarfBuzz

// HarfBuzz owns the font data and performs shaping in unscaled font units.
public final class FontFace: @unchecked Sendable {
    let face: OpaquePointer
    let font: OpaquePointer
    public let path: String
    /// Whether this face serves a character that its own glyphs do not spell, asked once for each.
    private let composed = Mutex<[Character: Bool]>([:])
    public internal(set) var postScript: String
    public internal(set) var family: String
    public internal(set) var fullName: String
    var stated: StatedMetrics?
    public let subfamily: String
    public let units: UInt32
    /// The ASCII digits' glyphs that stand in an advance other than the file's.
    private let digits: [hb_codepoint_t: DigitCell]
    /// What replaces the face's own advances of Japanese characters.
    private let japanese: JapaneseAdvances?

    private init(_ other: FontFace, digits: [hb_codepoint_t: DigitCell] = [:], japanese: JapaneseAdvances? = nil) {
        face = hb_face_reference(other.face)
        font = hb_font_reference(other.font)
        path = other.path
        postScript = other.postScript
        family = other.family
        fullName = other.fullName
        subfamily = other.subfamily
        units = other.units
        self.digits = digits
        self.japanese = japanese
    }

    fileprivate func withAdvances(_ japanese: JapaneseAdvances) -> FontFace {
        FontFace(self, japanese: japanese)
    }

    /// The face with each ASCII digit in the middle of the advance that `other` gives it, unkerned.
    /// Both have the same units per em.
    public func withDigitAdvances(of other: FontFace) -> FontFace {
        let member = "UIFont.monospacedDigitSystemFont(ofSize:weight:)"
        guard other.units == units else { nashiUnimplemented(member) }
        var cells: [hb_codepoint_t: DigitCell] = [:]
        for scalar in UInt32(0x30)...UInt32(0x39) {
            guard let own = nominalGlyph(scalar), let theirs = other.nominalGlyph(scalar) else {
                nashiUnimplemented(member)
            }
            let width = other.advance(hb_codepoint_t(theirs))
            cells[hb_codepoint_t(own)] = DigitCell(advance: width, shift: (width - advance(hb_codepoint_t(own))) / 2)
        }
        return FontFace(self, digits: cells)
    }

    func advance(_ glyph: hb_codepoint_t) -> CGFloat {
        digits[glyph]?.advance ?? CGFloat(hb_font_get_glyph_h_advance(font, glyph))
    }

    /// How far right of the file's place the glyph is drawn.
    func shift(_ glyph: hb_codepoint_t) -> CGFloat { digits[glyph]?.shift ?? 0 }

    // Shapes the buffer, then puts the digits in their cells. No pair with a digit is kerned,
    // and a mark stays where it was on its digit.
    private func shapeBuffer(_ buffer: OpaquePointer, _ features: [hb_feature_t]) {
        hb_shape(font, buffer, features, UInt32(features.count))
        guard !digits.isEmpty else { return }
        var count: UInt32 = 0
        guard let glyphs = hb_buffer_get_glyph_infos(buffer, &count),
              let positions = hb_buffer_get_glyph_positions(buffer, nil) else { return }
        var base: Int?
        for index in 0..<Int(count) {
            let glyph = glyphs[index].codepoint
            guard positions[index].x_advance != 0 else {
                if let base { positions[index].x_offset -= hb_position_t(shift(glyphs[base].codepoint)) }
                continue
            }
            if let cell = digits[glyph] {
                positions[index].x_advance = hb_position_t(cell.advance)
                if let base, digits[glyphs[base].codepoint] == nil {
                    positions[base].x_advance = hb_font_get_glyph_h_advance(font, glyphs[base].codepoint)
                }
            }
            base = index
        }
    }

    public init?(path: String) {
        var status = stat()
        guard stat(path, &status) == 0, status.st_mode & S_IFMT == S_IFREG,
              let blob = hb_blob_create_from_file_or_fail(path) else { return nil }
        defer { hb_blob_destroy(blob) }
        let face = hb_face_create(blob, 0)!
        guard hb_face_get_glyph_count(face) > 0 else {
            hb_face_destroy(face)
            return nil
        }
        self.face = face
        self.path = path
        digits = [:]
        japanese = nil
        units = hb_face_get_upem(face)
        font = hb_font_create(face)!
        hb_ot_font_set_funcs(font)
        hb_font_set_scale(font, Int32(units), Int32(units))
        hb_font_make_immutable(font)
        func name(_ id: hb_ot_name_id_predefined_t) -> String {
            var length: UInt32 = 0
            let needed = hb_ot_name_get_utf8(face, id.rawValue, nil, &length, nil)
            var bytes = [CChar](repeating: 0, count: Int(needed) + 1)
            length = needed + 1
            hb_ot_name_get_utf8(face, id.rawValue, nil, &length, &bytes)
            return String(decoding: bytes.prefix(while: { $0 != 0 }).map { UInt8(bitPattern: $0) }, as: UTF8.self)
        }
        postScript = name(HB_OT_NAME_ID_POSTSCRIPT_NAME)
        family = name(HB_OT_NAME_ID_FONT_FAMILY)
        fullName = name(HB_OT_NAME_ID_FULL_NAME)
        subfamily = name(HB_OT_NAME_ID_FONT_SUBFAMILY)
    }

    deinit {
        hb_font_destroy(font)
        hb_face_destroy(face)
    }

    /// The scalars the face's character map covers.
    public var scalarRanges: [ClosedRange<UInt32>] {
        let set = hb_set_create()!
        defer { hb_set_destroy(set) }
        hb_face_collect_unicodes(face, set)
        var ranges: [ClosedRange<UInt32>] = []
        var first: hb_codepoint_t = 0
        var last = hb_codepoint_t.max // HB_SET_VALUE_INVALID starts the walk.
        while hb_set_next_range(set, &first, &last) != 0 { ranges.append(first...last) }
        return ranges
    }

    private func metric(_ tag: hb_ot_metrics_tag_t) -> CGFloat {
        if let value = statedMetric(tag) { return value }
        var value: hb_position_t = 0
        hb_ot_metrics_get_position_with_fallback(font, tag, &value)
        return CGFloat(value)
    }

    public var ascender: CGFloat { metric(HB_OT_METRICS_TAG_HORIZONTAL_ASCENDER) }
    public var descender: CGFloat { metric(HB_OT_METRICS_TAG_HORIZONTAL_DESCENDER) }
    public var leading: CGFloat { metric(HB_OT_METRICS_TAG_HORIZONTAL_LINE_GAP) }
    public var capHeight: CGFloat { metric(HB_OT_METRICS_TAG_CAP_HEIGHT) }
    public var xHeight: CGFloat { metric(HB_OT_METRICS_TAG_X_HEIGHT) }

    /// The weight class and whether the face is italic or slanted.
    public var weight: CGFloat { CGFloat(hb_style_get_value(font, HB_STYLE_TAG_WEIGHT)) }
    public var isSlanted: Bool {
        hb_style_get_value(font, HB_STYLE_TAG_ITALIC) != 0 || hb_style_get_value(font, HB_STYLE_TAG_SLANT_ANGLE) != 0
    }

    private func hasGlyph(_ scalar: UInt32) -> Bool {
        var glyph: hb_codepoint_t = 0
        return hb_font_get_nominal_glyph(font, scalar, &glyph) != 0 && glyph != 0
    }

    // The printable ASCII repertoire of a fixed-width face has a single
    // design advance. This also recognizes dual-width fonts with full-width
    // ideographs and half-width Latin glyphs.
    public var hasFixedLatinAdvance: Bool {
        var advance: hb_position_t?
        for scalar in UInt32(0x20)...UInt32(0x7e) {
            var glyph: hb_codepoint_t = 0
            guard hb_font_get_nominal_glyph(font, scalar, &glyph) != 0, glyph != 0 else { return false }
            let width = hb_font_get_glyph_h_advance(font, glyph)
            guard width > 0, advance == nil || advance == width else { return false }
            advance = width
        }
        return true
    }

    private func supportsScalar(_ scalar: Unicode.Scalar) -> Bool {
        // Tabs and other control characters need layout beyond glyph shaping.
        guard scalar.properties.generalCategory != .control else { return false }
        if scalar.properties.isDefaultIgnorableCodePoint || hasGlyph(scalar.value) { return true }
        // U45 records BIZ metrics for U+2011, which HarfBuzz can substitute from U+2010.
        return scalar.value == 0x2011 && hasGlyph(0x2010)
    }

    public func supports(_ text: String, canonicalForms: (String) -> [String]) -> Bool {
        text.allSatisfy { character in
            if character.isNewline || character.unicodeScalars.allSatisfy(supportsScalar) { return true }
            // HarfBuzz can compose or decompose canonically equivalent glyphs.
            if let known = composed.withLock({ $0[character] }) { return known }
            let served = canonicalForms(String(character)).contains { $0.unicodeScalars.allSatisfy(supportsScalar) }
            composed.withLock { $0[character] = served }
            return served
        }
    }

    // Splits text where the face that serves it changes. A character goes to the first of this
    // face and the later ones that has it; a later face is asked for only when this one lacks a
    // character. Nil when no face has a character.
    public func runs(_ text: String, then later: [() -> FontFace?],
                     canonicalForms: (String) -> [String]) -> [(face: FontFace, text: String)]? {
        func serves(_ face: FontFace, _ text: String) -> Bool {
            face.supports(text, canonicalForms: canonicalForms)
        }
        if serves(self, text) { return [(self, text)] }
        var runs: [(face: FontFace, text: String)] = []
        for character in text {
            let cluster = String(character)
            var selected = serves(self, cluster) ? self : nil
            for next in later where selected == nil {
                if let face = next(), serves(face, cluster) { selected = face }
            }
            guard let selected else { return nil }
            if runs.last?.face === selected {
                runs[runs.count - 1].text += cluster
            } else {
                runs.append((selected, cluster))
            }
        }
        return runs
    }

    // Shape outlines in the same font units as measurement. The graphics
    // backend rasterizes the quadratic and cubic contours.
    public func outlines(_ text: String) -> [(UInt8, [CGPoint])] {
        var pen = CGPoint.zero
        return positioned(Array(text.utf16), member: "Text glyph outlines").flatMap { info, position, advance, _ in
            let origin = CGPoint(x: pen.x + CGFloat(position.x_offset), y: pen.y + CGFloat(position.y_offset))
            pen.x += advance
            pen.y += CGFloat(position.y_advance)
            return outline(info.codepoint).map { kind, points in
                (kind, points.map { CGPoint(x: $0.x + origin.x, y: $0.y + origin.y) })
            }
        }
    }

    /// A glyph's contours in font units. A closing line back to the contour's start is left to
    /// the close element (docs/spec/CoreText/LineDrawing.md U8).
    public func outline(_ glyph: UInt32) -> [(UInt8, [CGPoint])] {
        guard glyph < hb_face_get_glyph_count(face) else { return [] }
        let functions = hb_draw_funcs_create()!
        defer { hb_draw_funcs_destroy(functions) }
        hb_draw_funcs_set_move_to_func(functions, { _, data, _, x, y, _ in
            data!.assumingMemoryBound(to: GlyphOutline.self).pointee.append(0, [CGPoint(x: CGFloat(x), y: CGFloat(y))])
        }, nil, nil)
        hb_draw_funcs_set_line_to_func(functions, { _, data, _, x, y, _ in
            data!.assumingMemoryBound(to: GlyphOutline.self).pointee.append(1, [CGPoint(x: CGFloat(x), y: CGFloat(y))])
        }, nil, nil)
        hb_draw_funcs_set_quadratic_to_func(functions, { _, data, _, cx, cy, x, y, _ in
            data!.assumingMemoryBound(to: GlyphOutline.self).pointee.append(2, [CGPoint(x: CGFloat(cx), y: CGFloat(cy)), CGPoint(x: CGFloat(x), y: CGFloat(y))])
        }, nil, nil)
        hb_draw_funcs_set_cubic_to_func(functions, { _, data, _, ax, ay, bx, by, x, y, _ in
            data!.assumingMemoryBound(to: GlyphOutline.self).pointee.append(3, [CGPoint(x: CGFloat(ax), y: CGFloat(ay)), CGPoint(x: CGFloat(bx), y: CGFloat(by)), CGPoint(x: CGFloat(x), y: CGFloat(y))])
        }, nil, nil)
        hb_draw_funcs_set_close_path_func(functions, { _, data, _, _ in
            data!.assumingMemoryBound(to: GlyphOutline.self).pointee.close()
        }, nil, nil)
        var outline = GlyphOutline()
        withUnsafeMutablePointer(to: &outline) { pointer in
            hb_font_draw_glyph(font, glyph, functions, UnsafeMutableRawPointer(pointer))
        }
        let shift = shift(glyph)
        guard shift != 0 else { return outline.commands }
        return outline.commands.map { kind, points in (kind, points.map { CGPoint(x: $0.x + shift, y: $0.y) }) }
    }

    /// The advance of what `outlines` draws of `text`, missing glyphs included, in font units.
    public func drawnAdvance(_ text: String) -> CGFloat {
        positioned(Array(text.utf16), member: "Text glyph outlines")
            .reduce(0) { $0 + $1.advance }
    }

    // Every glyph HarfBuzz makes of UTF-16 text, whose code units the clusters count.
    private func positioned(_ text: [UInt16], features: [ShapingFeature] = [], rightToLeft: Bool? = nil,
                            member: String) -> [(info: hb_glyph_info_t, position: hb_glyph_position_t, advance: CGFloat, nominal: CGFloat)] {
        guard let length = Int32(exactly: text.count) else { nashiUnimplemented(member) }
        let buffer = hb_buffer_create()!
        defer { hb_buffer_destroy(buffer) }
        hb_buffer_add_utf16(buffer, text, length, 0, length)
        hb_buffer_guess_segment_properties(buffer)
        if let rightToLeft {
            hb_buffer_set_direction(buffer, rightToLeft ? HB_DIRECTION_RTL : HB_DIRECTION_LTR)
        }
        hb_buffer_set_flags(buffer, HB_BUFFER_FLAG_REMOVE_DEFAULT_IGNORABLES)
        let settings = features.map { setting in
            hb_feature_t(tag: setting.tag.utf8.reduce(0) { $0 << 8 | hb_tag_t($1) }, value: setting.value,
                         start: UInt32(setting.range.lowerBound), end: UInt32(setting.range.upperBound))
        }
        shapeBuffer(buffer, settings)
        var count: UInt32 = 0
        let glyphs = hb_buffer_get_glyph_infos(buffer, &count)
        guard count > 0 else { return [] }
        guard let glyphs, let positions = hb_buffer_get_glyph_positions(buffer, nil) else {
            nashiUnimplemented(member)
        }
        return (0..<Int(count)).map { index in
            let info = glyphs[index], position = positions[index]
            let nominal = advance(info.codepoint)
            // A glyph that keeps no advance, such as a combining mark, gets none.
            guard let japanese, position.x_advance != 0, let ems = japanese.advance(scalar(of: text, at: Int(info.cluster)))
            else { return (info, position, CGFloat(position.x_advance), nominal) }
            let advance = ems * CGFloat(units)
            return (info, position, advance, advance)
        }
    }

    private func scalar(of text: [UInt16], at index: Int) -> UInt32 {
        let unit = text[index]
        guard UTF16.isLeadSurrogate(unit), index + 1 < text.count, UTF16.isTrailSurrogate(text[index + 1]) else {
            return UInt32(unit)
        }
        return 0x10000 + (UInt32(unit) - 0xD800) << 10 + (UInt32(text[index + 1]) - 0xDC00)
    }

    /// The advance of the missing glyph in font units.
    public var missingAdvance: CGFloat { CGFloat(hb_font_get_glyph_h_advance(font, 0)) }

    /// Whether shaping puts the start of `following` into a glyph of `text`, as a ligature does.
    public func joins(_ text: String, _ following: String, member: String) -> Bool {
        let own = text.utf16.count
        return !following.isEmpty
            && !positioned(Array((text + following).utf16), member: member).contains { $0.info.cluster == own }
    }

    /// The glyphs of `text`, shaped together with `following` so that the last glyph keeps its
    /// kerning with what comes after it.
    /// `rightToLeft` is the direction of the text; nil takes it from the text's script.
    public func shape(_ text: String, following: String = "", features: [ShapingFeature] = [],
                      rightToLeft: Bool? = nil, member: String) -> [ShapedGlyph] {
        let own = text.utf16.count
        let shaped = positioned(Array((text + following).utf16), features: features,
                                rightToLeft: rightToLeft, member: member)
        // A mark with no base before it keeps its own advance.
        let bare: Bool
        switch text.unicodeScalars.first?.properties.generalCategory {
        case .nonspacingMark, .spacingMark, .enclosingMark: bare = true
        default: bare = false
        }
        return shaped.filter { $0.info.cluster < own }.map { info, position, shapedAdvance, nominal in
                guard info.codepoint != 0 else { nashiUnimplemented(member) }
                // Shaping takes a mark's advance away; only a glyph that keeps one is kerned.
                let advance = bare && info.cluster == 0 && position.x_advance == 0
                    ? nominal : shapedAdvance
                return ShapedGlyph(glyph: info.codepoint, cluster: Int(info.cluster),
                                   advance: advance, adjustment: advance == 0 ? 0 : advance - nominal,
                                   offset: CGPoint(x: CGFloat(position.x_offset), y: CGFloat(position.y_offset)))
            }
    }

    /// The advance and glyph count of `text`, shaped as `shape` does.
    public func measure(_ text: String, following: String = "", member: String) -> (CGFloat, Int) {
        let glyphs = shape(text, following: following, member: member)
        return (glyphs.reduce(0) { $0 + $1.advance }, glyphs.count)
    }

    /// The ink box of a glyph in font units: its lower left corner from the glyph's origin, and
    /// its size.
    public func inkBox(_ glyph: UInt32, member: String) -> (x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat) {
        var extents = hb_glyph_extents_t()
        guard hb_font_get_glyph_extents(font, glyph, &extents) != 0 else { nashiUnimplemented(member) }
        return (CGFloat(extents.x_bearing) + shift(glyph), CGFloat(extents.y_bearing + extents.height),
                CGFloat(extents.width), CGFloat(-extents.height))
    }

    /// The ink rectangle of every glyph of `text` at its shaped position, and the advance of
    /// the whole, in font units with y up from the baseline. A blank glyph has an empty
    /// rectangle at its pen position.
    public func inkBoxes(_ text: String, member: String) 
            -> (boxes: [(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat)], advance: CGFloat) {
        guard let length = Int32(exactly: text.utf8.count) else { nashiUnimplemented(member) }
        let buffer = hb_buffer_create()!
        defer { hb_buffer_destroy(buffer) }
        hb_buffer_add_utf8(buffer, text, length, 0, length)
        hb_buffer_guess_segment_properties(buffer)
        hb_buffer_set_flags(buffer, HB_BUFFER_FLAG_REMOVE_DEFAULT_IGNORABLES)
        shapeBuffer(buffer, [])
        var count: UInt32 = 0
        let glyphs = hb_buffer_get_glyph_infos(buffer, &count)
        guard count > 0 else { return ([], 0) }
        guard let glyphs, let positions = hb_buffer_get_glyph_positions(buffer, nil) else {
            nashiUnimplemented(member)
        }
        var boxes: [(x: CGFloat, y: CGFloat, width: CGFloat, height: CGFloat)] = []
        var pen: CGFloat = 0
        for index in 0..<Int(count) {
            var extents = hb_glyph_extents_t()
            guard glyphs[index].codepoint != 0,
                  hb_font_get_glyph_extents(font, glyphs[index].codepoint, &extents) != 0 else {
                nashiUnimplemented(member)
            }
            let position = positions[index]
            let x = pen + CGFloat(position.x_offset) + shift(glyphs[index].codepoint) + CGFloat(extents.x_bearing)
            if extents.width == 0 || extents.height == 0 {
                boxes.append((pen, 0, 0, 0))
            } else {
                // HarfBuzz gives the top edge and a negative height.
                boxes.append((x, CGFloat(position.y_offset) + CGFloat(extents.y_bearing + extents.height),
                              CGFloat(extents.width), -CGFloat(extents.height)))
            }
            pen += CGFloat(position.x_advance)
        }
        return (boxes, pen)
    }
}

/// An OpenType feature set over a range of the shaped text's UTF-16 code units.
public struct ShapingFeature {
    let tag: String
    let value: UInt32
    let range: Range<Int>

    public init(tag: String, value: UInt32, range: Range<Int>) {
        self.tag = tag
        self.value = value
        self.range = range
    }
}

// What an attributed string may hold, besides Core Text's and Core Graphics' own objects, where
// Core Text takes a font or a color: UIKit's classes, which Core Text cannot name. UIKit sets these
// before it makes the first of either.
public enum HostTextObjects {
    /// Nil for what is no font Core Text can serve.
    public nonisolated(unsafe) static var font: (@Sendable (Any) -> (face: FontFace, size: CGFloat)?)?
    /// The `CGColor`, which this module does not name; nil for what is no color.
    public nonisolated(unsafe) static var color: (@Sendable (Any) -> AnyObject?)?
    /// Nil for what is no paragraph style of UIKit.
    public nonisolated(unsafe) static var paragraphStyle: (@Sendable (Any) -> HostParagraphStyle?)?
}

/// What a paragraph style asks of a layout, in the raw values of Core Text's enumerations
/// (docs/spec/CoreText/ParagraphStyles.md). UIKit's styles are read into it too.
public struct HostParagraphStyle: Equatable, Sendable {
    /// The characters of a decimal tab's column, a set of Foundation's, which this module does not
    /// name. Two are equal when they are one object.
    public final class Terminators: Equatable, Sendable {
        public let contains: @Sendable (Unicode.Scalar) -> Bool

        public init(contains: @escaping @Sendable (Unicode.Scalar) -> Bool) { self.contains = contains }

        public static func == (lhs: Terminators, rhs: Terminators) -> Bool { lhs === rhs }
    }

    public struct TabStop: Equatable, Sendable {
        public var alignment: UInt8
        public var location: CGFloat
        /// Nil for a tab that is not decimal.
        public var terminators: Terminators?

        public init(alignment: UInt8, location: CGFloat, terminators: Terminators? = nil) {
            self.alignment = alignment
            self.location = location
            self.terminators = terminators
        }
    }

    public static let defaultTabStops = (1...12).map { TabStop(alignment: 0, location: CGFloat($0) * 28) }

    public var alignment: UInt8 = 4
    public var firstLineHeadIndent: CGFloat = 0
    public var headIndent: CGFloat = 0
    public var tailIndent: CGFloat = 0
    public var tabStops = defaultTabStops
    public var defaultTabInterval: CGFloat = 0
    public var lineBreakMode: UInt8 = 0
    public var lineHeightMultiple: CGFloat = 0
    public var maximumLineHeight: CGFloat = 0
    public var minimumLineHeight: CGFloat = 0
    public var paragraphSpacing: CGFloat = 0
    public var paragraphSpacingBefore: CGFloat = 0
    public var baseWritingDirection: Int8 = -1
    public var maximumLineSpacing: CGFloat = 10_000_000
    public var minimumLineSpacing: CGFloat = 0
    public var lineSpacingAdjustment: CGFloat = 0
    public var lineBoundsOptions: UInt = 0

    public init() {}
}

/// One glyph of a shaped string, in font units. `cluster` counts UTF-16 code units.
public struct ShapedGlyph {
    public let glyph: UInt32
    public var cluster: Int
    public let advance: CGFloat
    /// What positioning added to the advance the font states for the glyph.
    public let adjustment: CGFloat
    public let offset: CGPoint

    public init(glyph: UInt32, cluster: Int, advance: CGFloat, adjustment: CGFloat, offset: CGPoint) {
        self.glyph = glyph
        self.cluster = cluster
        self.advance = advance
        self.adjustment = adjustment
        self.offset = offset
    }
}

/// A digit's advance and the shift that centres its outline in it, in font units.
struct DigitCell {
    let advance: CGFloat
    let shift: CGFloat
}

private struct GlyphOutline {
    var commands: [(UInt8, [CGPoint])] = []
    private var start: CGPoint?

    mutating func append(_ kind: UInt8, _ points: [CGPoint]) {
        if kind == 0 { start = points.first }
        commands.append((kind, points))
    }

    mutating func close() {
        if let last = commands.last, last.0 == 1, let end = last.1.first, let start, end.x == start.x, end.y == start.y {
            commands.removeLast()
        }
        commands.append((4, []))
    }
}

// The codes of CTFontManagerError (docs/spec/CoreText/FontRegistration.md).
public enum FontRegistrationFailure: Int {
    case fileNotFound = 101
    case invalidFontData = 104
    case alreadyRegistered = 105
    case duplicatedName = 305
}

// Each configured face is loaded lazily, at the first request for that face.
public enum SystemFontFaces {
    public static let regular = required("NASHI_SYSTEM_FONT_REGULAR", style: "Regular")
    public static let bold = required("NASHI_SYSTEM_FONT_BOLD", style: "Bold")
    public static let italic = required("NASHI_SYSTEM_FONT_ITALIC", style: "Italic")
    public static let boldItalic = required("NASHI_SYSTEM_FONT_BOLD_ITALIC", style: "BoldItalic")

    // The system faces with their digits in the widths of the monospaced ones (ADR-0307).
    public static let tabularRegular = regular.withDigitAdvances(of: monospacedRegular)
    public static let tabularBold = bold.withDigitAdvances(of: monospacedBold)
    public static let tabularItalic = italic.withDigitAdvances(of: monospacedItalic)
    public static let tabularBoldItalic = boldItalic.withDigitAdvances(of: monospacedBoldItalic)

    public static let monospacedRegular = monospaced("NASHI_SYSTEM_FONT_MONOSPACED_REGULAR", style: "Regular")
    public static let monospacedBold = monospaced("NASHI_SYSTEM_FONT_MONOSPACED_BOLD", style: "Bold")
    public static let monospacedItalic = monospaced("NASHI_SYSTEM_FONT_MONOSPACED_ITALIC", style: "Italic")
    public static let monospacedBoldItalic = monospaced("NASHI_SYSTEM_FONT_MONOSPACED_BOLD_ITALIC", style: "BoldItalic")

    // docs/spec/UIKit/system-font-fallback.md. Nil when no setting names the face and the
    // app carries none: the caller then traps on the character it cannot serve.
    private static let japaneseRegular = load("NASHI_SYSTEM_FONT_JAPANESE_REGULAR",
                                              bundled: ".nashi-fallback-fonts/BIZUDGothic-Regular.ttf").face
    private static let japaneseBold = load("NASHI_SYSTEM_FONT_JAPANESE_BOLD",
                                           bundled: ".nashi-fallback-fonts/BIZUDGothic-Bold.ttf").face

    // The faces that serve what the system font's Latin face lacks. `systemSize` is the point
    // size of the system font, which sets Japanese text narrower than the face does; nil for a
    // font asked for by name, which keeps the face's advances.
    public static func cascade(bold: Bool, systemSize: CGFloat?) -> [() -> FontFace?] {
        [{
            guard let face = bold ? japaneseBold : japaneseRegular else { return nil }
            guard let systemSize else { return face }
            let advances = JapaneseAdvances(pointSize: systemSize)
            // One object for one face and rule: runs of one face are told apart by identity.
            return trackedFaces.withLock { faces in
                let key = TrackedFace(bold: bold, advances: advances)
                if let made = faces[key] { return made }
                let made = face.withAdvances(advances)
                faces[key] = made
                return made
            }
        }]
    }

    private struct TrackedFace: Hashable {
        let bold: Bool
        let advances: JapaneseAdvances
    }
    private static let trackedFaces = Mutex<[TrackedFace: FontFace]>([:])

    private static func required(_ variable: String, style: String) -> FontFace {
        let (face, path) = load(variable, bundled: ".nashi-system-fonts/LiberationSans-\(style).ttf")
        guard let face else { fatalError("\(variable) is absent and no readable default font exists at \(path)") }
        return face
    }

    // ADR-0307: with neither a setting nor a staged file, the file beside the italic system face.
    private static func monospaced(_ variable: String, style: String) -> FontFace {
        let file = "LiberationMono-\(style).ttf"
        let (face, path) = load(variable, bundled: ".nashi-system-fonts/" + file)
        if let face { return face }
        if let italic = getenv("NASHI_SYSTEM_FONT_ITALIC").map({ String(cString: $0) }),
           italic.hasPrefix("/"), let slash = italic.lastIndex(of: "/"),
           let beside = FontFace(path: italic[...slash] + file) {
            return beside
        }
        fatalError("\(variable) is absent and no readable default font exists at \(path)")
    }

    // The face a setting names, else the one staged with the app; the path is the one tried.
    static func load(_ variable: String, bundled: String) -> (face: FontFace?, path: String) {
        if let value = getenv(variable) {
            let path = String(cString: value)
            guard !path.isEmpty else { fatalError("\(variable) is empty") }
            guard path.hasPrefix("/") else { fatalError("\(variable) is not an absolute path") }
            guard let face = FontFace(path: path) else { fatalError("\(variable) names no readable font file") }
            return (face, path)
        }
        // ADR-0271: nashi build stages these files beside the executable.
        guard let executable = realpath("/proc/self/exe", nil) else {
            fatalError("\(variable) is absent and the executable path is unavailable")
        }
        defer { free(executable) }
        let directory = String(cString: executable).split(separator: "/", omittingEmptySubsequences: false).dropLast().joined(separator: "/")
        let path = directory + "/" + bundled
        let face = FontFace(path: path)
        // A damaged staged file is not an absent one.
        guard face != nil || access(path, F_OK) != 0 else {
            fatalError("\(variable) is absent and no readable default font exists at \(path)")
        }
        return (face, path)
    }
}

public final class FontRegistry: Sendable {
    private static let registry = FontRegistry()
    private static let appFontsRegistered = Mutex(false)
    private let faces = Mutex<[String: (face: FontFace, path: String)]>([:])
    private let everRegistered = Mutex<[String: FontFace]>([:])

    // Every user of a font comes through here, so the app's own fonts are there before the first
    // use. The caller reads their paths: this library is also built without Foundation's Bundle.
    public static func shared(appFonts: () -> [String]) -> FontRegistry {
        appFontsRegistered.withLock { registered in
            guard !registered else { return }
            // A file that cannot be registered leaves the others (docs/spec/UIKit/AppFonts.md R3).
            for path in appFonts() { _ = registry.register(path) }
            registered = true
        }
        return registry
    }

    public func register(_ path: String) -> FontRegistrationFailure? {
        guard let face = FontFace(path: path) else {
            return access(path, F_OK) == 0 ? .invalidFontData : .fileNotFound
        }
        return faces.withLock { faces in
            let key = face.postScript.lowercased()
            if let other = faces[key] { return other.path == path ? .alreadyRegistered : .duplicatedName }
            faces[key] = (face, path)
            everRegistered.withLock { $0[key] = face }
            return nil
        }
    }

    /// Removes the registration made from exactly this path. False when there is none.
    public func unregister(_ path: String) -> Bool {
        faces.withLock { faces in
            guard let key = faces.first(where: { $0.value.path == path })?.key else { return false }
            faces[key] = nil
            return true
        }
    }

    public func registeredFaces() -> [FontFace] {
        faces.withLock { $0.values.map(\.face) }
    }

    public func lookup(_ name: String) -> FontFace? {
        faces.withLock { faces in
            let key = name.lowercased()
            if let exact = faces[key] { return exact.face }
            let registered = faces.values.map(\.face)
            if let full = registered.first(where: { $0.fullName.lowercased() == key }) { return full }
            let family = registered.filter { $0.family.lowercased() == key }
            if let regular = family.first(where: { $0.subfamily.lowercased() == "regular" }) { return regular }
            return family.sorted(by: { $0.postScript < $1.postScript }).first ?? NamedSystemFonts.face(named: name)
        }
    }

    // Unregistering keeps a face listed (spec memo of UIFontDescriptor, P22), though no name finds it.
    public var listedFamilyNames: [String] {
        everRegistered.withLock { Set($0.values.map(\.family)).sorted() }
    }

    public func listedFaces(family: String) -> [FontFace] {
        everRegistered.withLock { Self.ordered(Array($0.values), family: family) }
    }

    /// The registered faces of a family.
    public func faces(family: String) -> [FontFace] {
        faces.withLock { Self.ordered($0.values.map(\.face), family: family) }
    }

    // Upright before italic and lighter before heavier.
    private static func ordered(_ faces: [FontFace], family: String) -> [FontFace] {
        func rank(_ face: FontFace) -> Int {
            let subfamily = face.subfamily.lowercased()
            return (subfamily.contains("italic") ? 2 : 0) + (subfamily.contains("bold") ? 1 : 0)
        }
        let family = family.lowercased()
        return faces.filter { $0.family.lowercased() == family }
            .sorted { rank($0) != rank($1) ? rank($0) < rank($1) : $0.postScript < $1.postScript }
    }

    public func hasFace(subfamily: String) -> Bool {
        let subfamily = subfamily.lowercased()
        return faces.withLock { faces in faces.values.contains { $0.face.subfamily.lowercased() == subfamily } }
    }

    /// The registered faces of the face's family with the style, by PostScript name.
    public func variants(of face: FontFace, bold: Bool, italic: Bool) -> [FontFace] {
        faces.withLock { faces in
            faces.values.map(\.face).filter {
                let subfamily = $0.subfamily.lowercased()
                return $0.family == face.family
                    && subfamily.contains("bold") == bold
                    && subfamily.contains("italic") == italic
            }.sorted { $0.postScript < $1.postScript }
        }
    }
}
