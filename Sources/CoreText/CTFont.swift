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

    func measure(_ text: String) -> (CGFloat, Int) {
        let buffer = hb_buffer_create()!
        defer { hb_buffer_destroy(buffer) }
        hb_buffer_add_utf8(buffer, text, -1, 0, -1)
        hb_buffer_guess_segment_properties(buffer)
        hb_buffer_set_flags(buffer, HB_BUFFER_FLAG_REMOVE_DEFAULT_IGNORABLES)
        hb_shape(font, buffer, nil, 0)
        var count: UInt32 = 0
        let positions = hb_buffer_get_glyph_positions(buffer, &count)
        var advance: CGFloat = 0
        if let positions {
            for index in 0..<Int(count) {
                advance += CGFloat(positions[index].x_advance)
            }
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

    internal func measure(_ text: String) -> (CGFloat, Int) {
        let (width, count) = face.measure(text)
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
