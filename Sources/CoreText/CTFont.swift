// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Foundation
internal import NashiRuntime
internal import CNashiHarfBuzz

// HarfBuzz owns the font data and performs shaping in unscaled font units.
internal final class FontFace: @unchecked Sendable {
    let face: OpaquePointer
    let font: OpaquePointer
    let postScript: String
    let family: String
    let fullName: String
    let subfamily: String
    let units: UInt32

    init?(path: String) {
        guard let blob = hb_blob_create_from_file_or_fail(path) else { return nil }
        defer { hb_blob_destroy(blob) }
        let face = hb_face_create(blob, 0)!
        guard hb_face_get_glyph_count(face) > 0 else {
            hb_face_destroy(face)
            return nil
        }
        self.face = face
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
            return String(cString: bytes)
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

    func metric(_ tag: hb_ot_metrics_tag_t) -> CGFloat {
        var value: hb_position_t = 0
        hb_ot_metrics_get_position_with_fallback(font, tag, &value)
        return CGFloat(value)
    }

    private func hasGlyph(_ scalar: UInt32) -> Bool {
        var glyph: hb_codepoint_t = 0
        return hb_font_get_nominal_glyph(font, scalar, &glyph) != 0 && glyph != 0
    }

    private func supportsScalar(_ scalar: Unicode.Scalar) -> Bool {
        // Tabs and other control characters need layout beyond glyph shaping.
        guard scalar.properties.generalCategory != .control else { return false }
        if scalar.properties.isDefaultIgnorableCodePoint || hasGlyph(scalar.value) { return true }
        // U45 records BIZ metrics for U+2011, which HarfBuzz can substitute from U+2010.
        return scalar.value == 0x2011 && hasGlyph(0x2010)
    }

    func supports(_ text: String) -> Bool {
        text.allSatisfy { character in
            if character.isNewline || character.unicodeScalars.allSatisfy(supportsScalar) { return true }
            // HarfBuzz can compose or decompose canonically equivalent glyphs.
            let cluster = String(character)
            return cluster.precomposedStringWithCanonicalMapping.unicodeScalars.allSatisfy(supportsScalar)
                || cluster.decomposedStringWithCanonicalMapping.unicodeScalars.allSatisfy(supportsScalar)
        }
    }

    func measure(_ text: String, member: String) -> (CGFloat, Int) {
        guard let length = Int32(exactly: text.utf8.count) else { nashiUnimplemented(member) }
        let buffer = hb_buffer_create()!
        defer { hb_buffer_destroy(buffer) }
        hb_buffer_add_utf8(buffer, text, length, 0, length)
        hb_buffer_guess_segment_properties(buffer)
        hb_buffer_set_flags(buffer, HB_BUFFER_FLAG_REMOVE_DEFAULT_IGNORABLES)
        hb_shape(font, buffer, nil, 0)
        var count: UInt32 = 0
        let glyphs = hb_buffer_get_glyph_infos(buffer, &count)
        guard count > 0 else { return (0, 0) }
        guard let glyphs, let positions = hb_buffer_get_glyph_positions(buffer, nil) else {
            nashiUnimplemented(member)
        }
        var advance: CGFloat = 0
        for index in 0..<Int(count) {
            guard glyphs[index].codepoint != 0 else { nashiUnimplemented(member) }
            advance += CGFloat(positions[index].x_advance)
        }
        return (advance, Int(count))
    }
}

public class CTFont: Hashable {
    internal let face: FontFace
    internal let size: CGFloat
    internal let matrix: CGAffineTransform
    internal var scale: CGFloat { size / CGFloat(face.units) }

    internal init(face: FontFace, size: CGFloat, matrix: CGAffineTransform) {
        self.face = face
        self.size = size
        self.matrix = matrix
    }

    public static func == (lhs: CTFont, rhs: CTFont) -> Bool {
        lhs.face.postScript == rhs.face.postScript && lhs.size == rhs.size && lhs.matrix == rhs.matrix
    }

    public func hash(into hasher: inout Hasher) {
        hasher.combine(face.postScript)
        hasher.combine(size)
    }

    internal func measure(_ text: String, member: String) -> (CGFloat, Int) {
        let (width, count) = face.measure(text, member: member)
        return (width * scale, count)
    }
}

public func CTFontCreateWithName(
    _ name: CFString, _ size: CGFloat, _ matrix: UnsafePointer<CGAffineTransform>?
) -> CTFont {
    precondition(size.isFinite && size >= 0)
    let transform = matrix?.pointee ?? .identity
    guard transform == .identity else { nashiUnimplemented("CTFontCreateWithName(_:_:_:)") }
    return CTFont(face: FontRegistry.shared.match(name), size: size == 0 ? 12 : size, matrix: transform)
}

public func CTFontGetSize(_ font: CTFont) -> CGFloat { font.size }
public func CTFontGetAscent(_ font: CTFont) -> CGFloat {
    font.face.metric(HB_OT_METRICS_TAG_HORIZONTAL_ASCENDER) * font.scale
}
public func CTFontGetDescent(_ font: CTFont) -> CGFloat {
    -font.face.metric(HB_OT_METRICS_TAG_HORIZONTAL_DESCENDER) * font.scale
}
public func CTFontGetLeading(_ font: CTFont) -> CGFloat {
    font.face.metric(HB_OT_METRICS_TAG_HORIZONTAL_LINE_GAP) * font.scale
}
public func CTFontGetUnitsPerEm(_ font: CTFont) -> UInt32 { font.face.units }
public func CTFontGetCapHeight(_ font: CTFont) -> CGFloat {
    font.face.metric(HB_OT_METRICS_TAG_CAP_HEIGHT) * font.scale
}
public func CTFontGetXHeight(_ font: CTFont) -> CGFloat {
    font.face.metric(HB_OT_METRICS_TAG_X_HEIGHT) * font.scale
}
public func CTFontCopyPostScriptName(_ font: CTFont) -> CFString { font.face.postScript }
public func CTFontCopyFamilyName(_ font: CTFont) -> CFString { font.face.family }
public var kCTFontAttributeName: CFString { "NSFont" }
