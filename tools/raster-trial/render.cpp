// SPDX-License-Identifier: Apache-2.0
#include <algorithm>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <stdexcept>
#include <vector>
#ifdef USE_BLEND
#include <blend2d.h>
#else
#include <ft2build.h>
#include FT_FREETYPE_H
#include FT_OUTLINE_H
#include <pixman.h>
#endif

using Bytes = std::vector<uint8_t>;
struct Point { double x, y; int tag; };
using Contour = std::vector<Point>;
using Shape = std::vector<Contour>;

#ifdef USE_BLEND
static void check(BLResult result) {
    if (result != BL_SUCCESS) throw std::runtime_error("Blend2D failure");
}
#endif

static Bytes raster(int w, int h, const Shape& shape, bool evenOdd) {
    Bytes mask(w * h);
#ifdef USE_BLEND
    BLPath path;
    for (const auto& contour : shape) {
        check(path.moveTo(contour.front().x, h - contour.front().y));
        for (size_t i = 1; i < contour.size(); ++i) {
            auto p = contour[i];
            if (p.tag == 1) check(path.lineTo(p.x, h - p.y));
            else {
                auto q = contour.at(++i), r = contour.at(++i);
                check(path.cubicTo(p.x, h-p.y, q.x, h-q.y, r.x, h-r.y));
            }
        }
        check(path.close());
    }
    BLImage image(w, h, BL_FORMAT_A8);
    BLContext ctx(image);
    check(ctx.clearAll());
    check(ctx.setFillRule(evenOdd ? BL_FILL_RULE_EVEN_ODD : BL_FILL_RULE_NON_ZERO));
    check(ctx.fillPath(path, BLRgba32(0xffffffff)));
    check(ctx.end());
    BLImageData data;
    check(image.getData(&data));
    for (int y = 0; y < h; ++y)
        std::copy_n(static_cast<uint8_t*>(data.pixelData) + y*data.stride, w, mask.data()+y*w);
#else
    std::vector<FT_Vector> points;
    std::vector<char> tags;
    std::vector<short> ends;
    for (const auto& contour : shape) {
        for (auto p : contour) {
            points.push_back({std::lround(p.x*64), std::lround(p.y*64)});
            tags.push_back(p.tag == 1 ? FT_CURVE_TAG_ON : FT_CURVE_TAG_CUBIC);
        }
        ends.push_back(points.size()-1);
    }
    if (points.empty()) return mask;
    FT_Outline outline{short(ends.size()), short(points.size()), points.data(), tags.data(), ends.data(),
                       evenOdd ? FT_OUTLINE_EVEN_ODD_FILL : 0};
    FT_Bitmap bitmap{};
    bitmap.width = w; bitmap.rows = h; bitmap.pitch = w;
    bitmap.buffer = mask.data(); bitmap.num_grays = 256; bitmap.pixel_mode = FT_PIXEL_MODE_GRAY;
    FT_Library library;
    if (FT_Init_FreeType(&library)) throw std::runtime_error("FreeType init");
    auto result = FT_Outline_Get_Bitmap(library, &outline, &bitmap);
    FT_Done_FreeType(library);
    if (result) throw std::runtime_error("FreeType raster failure");
#endif
    return mask;
}

int main() {
    try {
        int w, h, count;
        if (!(std::cin >> w >> h >> count) || w < 1 || h < 1 || w > 1024 || h > 1024 || count < 0 || count > 100)
            throw std::runtime_error("invalid scene");
        std::vector<uint32_t> pixels(w*h);
        Bytes clip(w*h, 255);
#ifdef USE_BLEND
        BLImage dest;
        check(dest.createFromData(w, h, BL_FORMAT_PRGB32, pixels.data(), w*4));
        BLContext ctx(dest);
#else
        auto dest = pixman_image_create_bits(PIXMAN_a8r8g8b8, w, h, pixels.data(), w*4);
        if (!dest) throw std::runtime_error("pixman destination");
#endif
        for (int i = 0; i < count; ++i) {
            int op, aa, odd, n, r, g, b, a;
            if (!(std::cin >> op >> aa >> odd >> r >> g >> b >> a >> n) || n < 0 || n > 100
                || op < 0 || op > 4 || aa < 0 || aa > 1 || odd < 0 || odd > 1
                || std::min({r,g,b,a}) < 0 || std::max({r,g,b,a}) > 255)
                throw std::runtime_error("invalid operation");
            Shape shape(n);
            for (auto& contour : shape) {
                int m;
                if (!(std::cin >> m) || m < 1 || m > 100) throw std::runtime_error("invalid contour");
                contour.resize(m);
                for (auto& p : contour)
                    if (!(std::cin >> p.x >> p.y >> p.tag) || !std::isfinite(p.x) || !std::isfinite(p.y)
                        || std::abs(p.x)>4096 || std::abs(p.y)>4096 || (p.tag!=1 && p.tag!=2))
                        throw std::runtime_error("invalid point");
                if (contour.front().tag != 1) throw std::runtime_error("invalid start point");
                for (size_t j=1; j<contour.size(); ++j) {
                    if (contour[j].tag == 1) continue;
                    if (j+2>=contour.size() || contour[j+1].tag!=2 || contour[j+2].tag!=1)
                        throw std::runtime_error("invalid cubic");
                    j+=2;
                }
            }
            if (op == 4) { std::fill(clip.begin(),clip.end(),255); continue; }
            Bytes mask = raster(w,h,shape,odd);
            for (size_t j = 0; j < mask.size(); ++j) {
                if (!aa) mask[j] = mask[j] ? 255 : 0;
                mask[j] = (mask[j]*clip[j]+127)/255;
            }
            if (op == 1) { clip = mask; continue; }
            int stride = (w+3)&~3;
            Bytes padded(stride*h);
            for (int y=0; y<h; ++y) std::copy_n(mask.data()+y*w,w,padded.data()+y*stride);
#ifdef USE_BLEND
            check(ctx.setCompOp(op == 2 || op == 3 ? BL_COMP_OP_SRC_COPY : BL_COMP_OP_SRC_OVER));
            BLImage maskImage;
            check(maskImage.createFromData(w,h,BL_FORMAT_A8,padded.data(),stride));
            check(ctx.fillMask(BLPointI(0,0),maskImage,op==2 ? BLRgba32(0) : BLRgba32(r,g,b,a)));
            check(ctx.flush(BL_CONTEXT_FLUSH_SYNC));
#else
            pixman_color_t color{uint16_t(r*257*a/255),uint16_t(g*257*a/255),uint16_t(b*257*a/255),uint16_t(a*257)};
            auto solid = pixman_image_create_solid_fill(&color);
            auto coverage = pixman_image_create_bits(PIXMAN_a8,w,h,reinterpret_cast<uint32_t*>(padded.data()),stride);
            if (!solid || !coverage) throw std::runtime_error("pixman source");
            if (op == 2 || op == 3) {
                pixman_color_t opaque{0,0,0,65535};
                auto clear = pixman_image_create_solid_fill(&opaque);
                if (!clear) throw std::runtime_error("pixman clear");
                pixman_image_composite32(PIXMAN_OP_OUT_REVERSE,clear,coverage,dest,0,0,0,0,0,0,w,h);
                pixman_image_unref(clear);
            }
            if (op != 2)
                pixman_image_composite32(op == 3 ? PIXMAN_OP_ADD : PIXMAN_OP_OVER,solid,coverage,dest,0,0,0,0,0,0,w,h);
            pixman_image_unref(solid); pixman_image_unref(coverage);
#endif
        }
#ifdef USE_BLEND
        check(ctx.end());
        BLImageData data;
        check(dest.getData(&data));
        for (int y=0;y<h;++y) std::copy_n(reinterpret_cast<uint32_t*>(static_cast<uint8_t*>(data.pixelData)+y*data.stride),w,pixels.data()+y*w);
#else
        pixman_image_unref(dest);
#endif
        std::string trailing;
        if (std::cin >> trailing) throw std::runtime_error("trailing scene input");
        for (uint32_t p : pixels) {
            char rgba[] = {char(p>>16),char(p>>8),char(p),char(p>>24)};
            std::cout.write(rgba,4);
        }
        return std::cout ? 0 : 1;
    } catch (const std::exception& e) {
        std::cerr << e.what() << '\n';
        return 1;
    }
}
