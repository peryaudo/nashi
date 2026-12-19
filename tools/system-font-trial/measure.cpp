// SPDX-License-Identifier: Apache-2.0
#include <ft2build.h>
#include FT_FREETYPE_H
#include <cmath>
#include <iomanip>
#include <iostream>
#include <stdexcept>
#include <string>

static void check(FT_Error error, const char *operation) {
    if (error) throw std::runtime_error(std::string(operation) + ": " + std::to_string(error));
}

int main(int argc, char **argv) {
    try {
        if (argc < 3) throw std::runtime_error("usage: measure FONT POINT_SIZE [CODEPOINT ...]");
        size_t end;
        double size = std::stod(argv[2], &end);
        if (end != std::string(argv[2]).size() || !std::isfinite(size) || size < 1.0/64 || size > 1024)
            throw std::runtime_error("point size outside trial range");
        FT_Library library;
        check(FT_Init_FreeType(&library), "initialize FreeType");
        FT_Face face;
        check(FT_New_Face(library, argv[1], 0, &face), "open font");
        if (!FT_IS_SCALABLE(face) || face->units_per_EM == 0)
            throw std::runtime_error("expected scalable font");
        check(FT_Select_Charmap(face, FT_ENCODING_UNICODE), "select Unicode charmap");
        check(FT_Set_Char_Size(face, 0, std::lround(size * 64), 72, 72), "set size");
        double scale = size / face->units_per_EM;
        double width = 0;
        FT_UInt previous = 0;
        for (int i = 3; i < argc; ++i) {
            unsigned long code = std::stoul(argv[i], &end);
            if (end != std::string(argv[i]).size() || code > 0x10ffff || (code >= 0xd800 && code <= 0xdfff))
                throw std::runtime_error("invalid Unicode scalar");
            FT_UInt glyph = FT_Get_Char_Index(face, code);
            if (!glyph) throw std::runtime_error("missing glyph for scalar " + std::to_string(code));
            if (previous && FT_HAS_KERNING(face)) {
                FT_Vector kerning;
                check(FT_Get_Kerning(face, previous, glyph, FT_KERNING_UNSCALED, &kerning), "kerning");
                width += kerning.x * scale;
            }
            check(FT_Load_Glyph(face, glyph, FT_LOAD_NO_SCALE), "load glyph");
            width += face->glyph->advance.x * scale;
            previous = glyph;
        }
        std::cout << std::setprecision(17) << face->ascender * scale << ' '
                  << face->descender * scale << ' ' << face->height * scale << ' ' << width << '\n';
        check(FT_Done_Face(face), "close font");
        check(FT_Done_FreeType(library), "close FreeType");
        return 0;
    } catch (const std::exception &error) {
        std::cerr << error.what() << '\n';
        return 1;
    }
}
