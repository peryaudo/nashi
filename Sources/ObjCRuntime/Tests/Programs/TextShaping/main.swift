// SPDX-License-Identifier: Apache-2.0

import CNashiFreeType
import CNashiHarfBuzz

// The pinned test faces have a kerned AV pair. Measure in design units,
// then convert to points without applying pixel hinting.
precondition(CommandLine.arguments.count == 2)
var library: FT_Library?
precondition(FT_Init_FreeType(&library) == 0)
let renderer = library!
defer { precondition(FT_Done_FreeType(renderer) == 0) }
var face: FT_Face?
precondition(FT_New_Face(renderer, CommandLine.arguments[1], 0, &face) == 0)
let typeface = face!
defer { precondition(FT_Done_Face(typeface) == 0) }
let units = Int32(typeface.pointee.units_per_EM)
precondition(units > 0)
let hbFace = hb_ft_face_create_referenced(typeface)!
defer { hb_face_destroy(hbFace) }
let font = hb_font_create(hbFace)!
defer { hb_font_destroy(font) }
hb_ot_font_set_funcs(font)
hb_font_set_scale(font, units, units)
let buffer = hb_buffer_create()!
defer { hb_buffer_destroy(buffer) }
hb_buffer_add_utf8(buffer, "AV", -1, 0, -1)
hb_buffer_guess_segment_properties(buffer)
hb_shape(font, buffer, nil, 0)
var count: UInt32 = 0
let glyphs = hb_buffer_get_glyph_infos(buffer, &count)!
precondition(count == 2)
let first = FT_Get_Char_Index(typeface, 65)
let second = FT_Get_Char_Index(typeface, 86)
precondition(first != 0 && second != 0)
precondition(glyphs[0].codepoint == first && glyphs[1].codepoint == second)
let positions = hb_buffer_get_glyph_positions(buffer, &count)!
precondition(count == 2)
precondition(positions[0].y_advance == 0 && positions[1].y_advance == 0)
let advance = positions[0].x_advance + positions[1].x_advance
let nominal = hb_font_get_glyph_h_advance(font, first) + hb_font_get_glyph_h_advance(font, second)
var kerning = FT_Vector()
precondition(FT_Get_Kerning(typeface, first, second, FT_KERNING_UNSCALED.rawValue, &kerning) == 0)
precondition(kerning.x < 0)
precondition(Int(advance) == Int(nominal) + kerning.x)
let width = Double(advance) * 16 / Double(units)
precondition(width > 16 && width < 24)
print("shaped and measured AV")
