// SPDX-License-Identifier: Apache-2.0

import CoreGraphics
import Glibc
internal import CNashiHarfBuzz

/// The opposite corners of a box in unscaled font units.
public typealias FontBox = (low: CGPoint, high: CGPoint)

/// What the font file says of the whole face and of single glyphs, in unscaled font units.
extension FontFace {
    public var glyphCount: Int { Int(hb_face_get_glyph_count(face)) }

    /// The glyph the character map gives `scalar`, or nil when it gives none.
    public func nominalGlyph(_ scalar: UInt32) -> UInt16? {
        var glyph: hb_codepoint_t = 0
        guard hb_font_get_nominal_glyph(font, scalar, &glyph) != 0, glyph != 0 else { return nil }
        return UInt16(exactly: glyph)
    }

    /// The name table's entry `id`, in English when the table has it, else in its first language.
    public func nameEntry(_ id: UInt32) -> String? {
        if isStandIn { return standInName(id) }
        var count: UInt32 = 0
        guard let entries = hb_ot_name_list_names(face, &count) else { return nil }
        let matching = UnsafeBufferPointer(start: entries, count: Int(count)).filter { $0.name_id == id }
        let english = matching.first { entry in
            guard let language = hb_language_to_string(entry.language) else { return false }
            return String(cString: language) == "en"
        }
        guard let entry = english ?? matching.first else { return nil }
        var length: UInt32 = 0
        let needed = hb_ot_name_get_utf8(face, entry.name_id, entry.language, &length, nil)
        var bytes = [CChar](repeating: 0, count: Int(needed) + 1)
        length = needed + 1
        hb_ot_name_get_utf8(face, entry.name_id, entry.language, &length, &bytes)
        return String(decoding: bytes.prefix(Int(length)).map { UInt8(bitPattern: $0) }, as: UTF8.self)
    }

    /// The big-endian 16-bit words of a table at `offsets`, or nil when the table is too short.
    private func words(_ tag: String, at offsets: [Int]) -> [UInt16]? {
        let code = tag.utf8.reduce(UInt32(0)) { $0 << 8 | UInt32($1) }
        let blob = hb_face_reference_table(face, code)!
        defer { hb_blob_destroy(blob) }
        var length: UInt32 = 0
        guard let data = hb_blob_get_data(blob, &length) else { return nil }
        guard offsets.allSatisfy({ $0 + 2 <= Int(length) }) else { return nil }
        return offsets.map { UInt16(UInt8(bitPattern: data[$0])) << 8 | UInt16(UInt8(bitPattern: data[$0 + 1])) }
    }

    /// The design box of all glyphs, from the `head` table.
    public var boundingBox: FontBox? {
        guard let box = words("head", at: [36, 38, 40, 42])?.map({ CGFloat(Int16(bitPattern: $0)) }) else { return nil }
        return (CGPoint(x: box[0], y: box[1]), CGPoint(x: box[2], y: box[3]))
    }

    /// The `post` table's italic angle in degrees.
    public var italicAngle: CGFloat? {
        guard let angle = words("post", at: [4, 6]) else { return nil }
        return CGFloat(Int32(bitPattern: UInt32(angle[0]) << 16 | UInt32(angle[1]))) / 65536
    }

    private func position(_ tag: hb_ot_metrics_tag_t) -> CGFloat? {
        var value: hb_position_t = 0
        guard hb_ot_metrics_get_position(font, tag, &value) != 0 else { return nil }
        return CGFloat(value)
    }

    public var underlinePosition: CGFloat? { position(HB_OT_METRICS_TAG_UNDERLINE_OFFSET) }
    public var underlineThickness: CGFloat? { position(HB_OT_METRICS_TAG_UNDERLINE_SIZE) }

    public func horizontalAdvance(_ glyph: UInt16) -> CGFloat {
        CGFloat(hb_font_get_glyph_h_advance(font, hb_codepoint_t(glyph)))
    }

    /// The `OS/2` table's typographic ascender.
    public var typographicAscender: CGFloat? {
        words("OS/2", at: [68]).map { CGFloat(Int16(bitPattern: $0[0])) }
    }

    /// The `vmtx` advance, or the typographic height of a face without vertical metrics.
    public func verticalAdvance(_ glyph: UInt16) -> CGFloat? {
        if words("vmtx", at: [0]) != nil {
            return -CGFloat(hb_font_get_glyph_v_advance(font, hb_codepoint_t(glyph)))
        }
        guard let typographic = words("OS/2", at: [68, 70])?.map({ CGFloat(Int16(bitPattern: $0)) }) else { return nil }
        return typographic[0] - typographic[1]
    }

    /// Whether `glyf` holds a record for the glyph, or nil when `head` or `loca` cannot say.
    public func hasOutlineRecord(_ glyph: UInt16) -> Bool? {
        guard let format = words("head", at: [50]) else { return nil }
        let size = format[0] == 0 ? 2 : 4
        let start = Int(glyph) * size
        guard let entries = words("loca", at: Array(stride(from: start, to: start + 2 * size, by: 2))) else { return nil }
        return entries.prefix(entries.count / 2) != entries.suffix(entries.count / 2)
    }

    /// The box of the glyph's outline, zero for a glyph without one, or nil when the file gives none.
    public func glyphBox(_ glyph: UInt16) -> FontBox? {
        var extents = hb_glyph_extents_t()
        guard hb_font_get_glyph_extents(font, hb_codepoint_t(glyph), &extents) != 0 else { return nil }
        guard extents.width != 0 || extents.height != 0 else { return (.zero, .zero) }
        // HarfBuzz measures downward from the top bearing, so its height is negative.
        let left = CGFloat(extents.x_bearing), top = CGFloat(extents.y_bearing)
        return (CGPoint(x: left, y: top + CGFloat(extents.height)), CGPoint(x: left + CGFloat(extents.width), y: top))
    }

    /// The `OS/2` table's weight class, width class, family class and selection flags.
    public var styleFields: (weight: UInt16, width: UInt16, familyClass: UInt16, selection: UInt16)? {
        words("OS/2", at: [4, 6, 30, 62]).map { ($0[0], $0[1], $0[2], $0[3]) }
    }

    /// Whether the `post` table marks the face as fixed pitch.
    public var isFixedPitch: Bool? {
        words("post", at: [12, 14]).map { $0 != [0, 0] }
    }

    /// The variation selectors of the character map's variation sequences.
    public var variationSelectors: [UInt32] {
        let set = hb_set_create()!
        defer { hb_set_destroy(set) }
        hb_face_collect_variation_selectors(face, set)
        var selectors: [UInt32] = []
        var selector = hb_codepoint_t.max // HB_SET_VALUE_INVALID starts the walk.
        while hb_set_next(set, &selector) != 0 { selectors.append(selector) }
        return selectors
    }

    public func hasTable(_ tag: UInt32) -> Bool {
        var tags = [hb_tag_t](repeating: 0, count: Int(hb_face_get_table_tags(face, 0, nil, nil)))
        var count = UInt32(tags.count)
        hb_face_get_table_tags(face, 0, &count, &tags)
        return tags.prefix(Int(count)).contains(tag)
    }

    /// The bytes of the file's table `tag`, or nil when it has none.
    public func tableBytes(_ tag: UInt32) -> [UInt8]? {
        guard hasTable(tag) else { return nil }
        let blob = hb_face_reference_table(face, tag)!
        defer { hb_blob_destroy(blob) }
        var length: UInt32 = 0
        guard let data = hb_blob_get_data(blob, &length) else { return [] }
        return UnsafeRawBufferPointer(start: data, count: Int(length)).map { $0 }
    }
}
