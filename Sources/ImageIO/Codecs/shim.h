// SPDX-License-Identifier: Apache-2.0
#include <stddef.h>
#include <stdio.h>
#include <jpeglib.h>
#include <jerror.h>
#include <gif_lib.h>
#include <webp/decode.h>
#include <webp/demux.h>
#include <png.h>
#include <zlib.h>
#include <setjmp.h>
#include <stdlib.h>
#include <string.h>
#include <math.h>

typedef struct {
    unsigned char *pixels;
    size_t width, height, stride;
    unsigned depth, channels, gray, bitmap;
    unsigned cmyk, palette_count, unsupported_profile, display_p3;
    unsigned char palette[768];
} NashiSourcePixels;

static inline void nashi_source_free(void *pixels) { free(pixels); }
static inline uint32_t nashi_png_chunk_crc(const unsigned char *bytes, size_t size) {
    return (uint32_t)crc32_z(0, bytes, size);
}

static inline uint32_t nashi_be32(const unsigned char *p) {
    return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | p[3];
}

static inline unsigned nashi_be16(const unsigned char *p) {
    return ((unsigned)p[0] << 8) | p[1];
}

static inline const unsigned char *nashi_icc_tag(const unsigned char *profile, const char *name,
                                                 size_t *length) {
    uint32_t count = nashi_be32(profile + 128);
    const unsigned char *tag = NULL;
    for (uint32_t i = 0; i < count; ++i) {
        const unsigned char *entry = profile + 132 + (size_t)i * 12;
        if (!memcmp(entry, name, 4)) {
            if (tag) return NULL;
            *length = nashi_be32(entry + 8);
            tag = profile + nashi_be32(entry + 4);
        }
    }
    return tag;
}

static inline double nashi_icc_fixed(const unsigned char *p) {
    return (int32_t)nashi_be32(p) / 65536.0;
}

// Recognize a matrix/TRC encoding with the sRGB curve, not the profile's descriptive name.
// Allow for rounding of the illuminant and fixed-point coefficients.
static inline int nashi_icc_matches(const unsigned char *profile, size_t size, const double matrix[3][3]) {
    if (size < 132 || nashi_be32(profile) != size || memcmp(profile + 36, "acsp", 4) ||
        memcmp(profile + 16, "RGB XYZ ", 8)) return 0;
    uint32_t count = nashi_be32(profile + 128);
    if (count > (size - 132) / 12) return 0;
    for (uint32_t i = 0; i < count; ++i) {
        const unsigned char *entry = profile + 132 + (size_t)i * 12;
        size_t offset = nashi_be32(entry + 4), length = nashi_be32(entry + 8);
        if (offset < 132 + (size_t)count * 12 || offset > size || length > size - offset) return 0;
        // A LUT-based profile cannot be identified solely by its matrix/TRCs.
        if (!memcmp(entry, "A2B", 3) || !memcmp(entry, "B2A", 3) ||
            !memcmp(entry, "D2B", 3) || !memcmp(entry, "B2D", 3)) return 0;
    }
    const char *xyz[] = {"rXYZ", "gXYZ", "bXYZ"};
    const char *trc[] = {"rTRC", "gTRC", "bTRC"};
    const double parameters[] = {2.4, 1/1.055, 0.055/1.055, 1/12.92, 0.04045, 0, 0};
    for (int c = 0; c < 3; ++c) {
        size_t length = 0;
        const unsigned char *tag = nashi_icc_tag(profile, xyz[c], &length);
        if (!tag || length != 20 || memcmp(tag, "XYZ ", 4)) return 0;
        for (int k = 0; k < 3; ++k)
            if (fabs(nashi_icc_fixed(tag + 8 + k*4) - matrix[c][k]) > 32.0/65536) return 0;
        tag = nashi_icc_tag(profile, trc[c], &length);
        if (!tag || length < 12) return 0;
        if (!memcmp(tag, "para", 4)) {
            unsigned kind = nashi_be16(tag + 8);
            unsigned n = kind == 3 ? 5 : kind == 4 ? 7 : 0;
            if (!n || length < 12 + n*4) return 0;
            for (unsigned k = 0; k < n; ++k)
                if (fabs(nashi_icc_fixed(tag + 12 + k*4) - parameters[k]) > 1.0/65536) return 0;
        } else if (!memcmp(tag, "curv", 4)) {
            uint32_t n = nashi_be32(tag + 8);
            // At least a knot per byte value is needed to distinguish the
            // sampled sRGB curve from a coarse linear approximation.
            if (n < 256 || n > (length - 12)/2) return 0;
            for (uint32_t k = 0; k < n; ++k) {
                double x = (double)k/(n-1);
                double y = x <= 0.04045 ? x/12.92 : pow((x+0.055)/1.055, 2.4);
                if (fabs(nashi_be16(tag + 12 + (size_t)k*2) - y*65535) > 1) return 0;
            }
        } else return 0;
    }
    return 1;
}

// The matrices are computed from the primaries at the D65 white point
// using the Bradford transform to the D50 white point.
static inline int nashi_icc_srgb(const unsigned char *profile, size_t size) {
    static const double matrix[3][3] = {{0.4360747, 0.2225045, 0.0139322},
                                        {0.3850649, 0.7168786, 0.0971045},
                                        {0.1430804, 0.0606169, 0.7141733}};
    return nashi_icc_matches(profile, size, matrix);
}

static inline int nashi_icc_display_p3(const unsigned char *profile, size_t size) {
    static const double matrix[3][3] = {{0.515121, 0.241196, -0.001053},
                                        {0.291977, 0.692245, 0.041885},
                                        {0.157104, 0.066574, 0.784073}};
    return nashi_icc_matches(profile, size, matrix);
}

static inline int nashi_png_has_icc(const unsigned char *bytes, size_t size) {
    int count = 0;
    for (size_t offset = 8; offset <= size && size - offset >= 8;) {
        uint32_t length = nashi_be32(bytes + offset);
        if (!memcmp(bytes + offset + 4, "iCCP", 4) && ++count == 2) return count;
        if (size - offset < 12 || length > size - offset - 12) break;
        offset += (size_t)length + 12;
    }
    return count;
}

typedef struct {
    NashiSourcePixels *out;
    png_infop info;
    size_t received_rows;
    // An incremental source's RGB image that may still be missing rows.
    int partial;
} NashiPNGInput;

static inline void nashi_png_info(png_structp png, png_infop info) {
    NashiPNGInput *input = png_get_progressive_ptr(png);
    NashiSourcePixels *out = input->out;
    if (out->unsupported_profile) {
        png_charp name;
        int compression;
        png_bytep profile;
        png_uint_32 length;
        if (out->unsupported_profile != 1 ||
            !png_get_iCCP(png, info, &name, &compression, &profile, &length) ||
            !nashi_icc_srgb(profile, length)) png_error(png, "unsupported ICC profile");
        out->unsupported_profile = 0;
    }
    png_set_crc_action(png, PNG_CRC_QUIET_USE, PNG_CRC_QUIET_USE);
    out->width = png_get_image_width(png, info);
    out->height = png_get_image_height(png, info);
    int color = png_get_color_type(png, info);
    int depth = png_get_bit_depth(png, info);
    int alpha = (color & PNG_COLOR_MASK_ALPHA) || png_get_valid(png, info, PNG_INFO_tRNS);
    out->gray = color == PNG_COLOR_TYPE_GRAY || color == PNG_COLOR_TYPE_GRAY_ALPHA;
    if (color == PNG_COLOR_TYPE_PALETTE) {
        if (alpha) png_set_palette_to_rgb(png);
        else {
            png_colorp palette;
            int count;
            if (!png_get_PLTE(png, info, &palette, &count) || count < 1 || count > 256)
                png_error(png, "invalid palette");
            out->palette_count = count;
            for (int i = 0; i < count; ++i) {
                out->palette[3*i] = palette[i].red;
                out->palette[3*i+1] = palette[i].green;
                out->palette[3*i+2] = palette[i].blue;
            }
            if (depth < 8) png_set_packing(png);
        }
    }
    if (out->gray && depth < 8) png_set_expand_gray_1_2_4_to_8(png);
    if (png_get_valid(png, info, PNG_INFO_tRNS)) png_set_tRNS_to_alpha(png);
    if (!out->palette_count && !out->gray && !alpha && depth <= 8) png_set_filler(png, 255, PNG_FILLER_AFTER);
    if (depth == 16) png_set_swap(png);
    png_set_interlace_handling(png);
    png_read_update_info(png, info);
    out->depth = png_get_bit_depth(png, info);
    out->channels = png_get_channels(png, info);
    out->stride = png_get_rowbytes(png, info);
    out->bitmap = (depth == 16 ? 4096 : 0) | (alpha ? (out->gray ? 3 : 1) : (!out->palette_count && !out->gray && depth <= 8 ? 5 : 0));
    if (!out->stride || out->height > SIZE_MAX / out->stride)
        png_error(png, "oversized PNG");
    out->pixels = calloc(out->height, out->stride);
    if (!out->pixels) png_error(png, "allocation failed");
}

static inline void nashi_png_row(png_structp png, png_bytep row, png_uint_32 y, int pass) {
    NashiPNGInput *input = png_get_progressive_ptr(png);
    NashiSourcePixels *out = input->out;
    if (row && y < out->height) {
        png_progressive_combine_row(png, out->pixels + y * out->stride, row);
        ++input->received_rows;
        // Until later Adam7 passes arrive, a pixel of an earlier one covers its block.
        if (input->partial && png_get_interlace_type(png, input->info) == PNG_INTERLACE_ADAM7 && pass < 6 &&
            PNG_ROW_IN_INTERLACE_PASS(y, pass)) {
            static const unsigned widths[] = {8, 4, 4, 2, 2, 1}, heights[] = {8, 8, 4, 4, 2, 2};
            for (size_t x = PNG_PASS_START_COL(pass); x < out->width; x += PNG_PASS_COL_OFFSET(pass))
                for (size_t dy = 0; dy < heights[pass] && y + dy < out->height; ++dy)
                    for (size_t dx = 0; dx < widths[pass] && x + dx < out->width; ++dx)
                        if (dx || dy)
                            memcpy(out->pixels + (y + dy) * out->stride + (x + dx) * out->channels,
                                   out->pixels + y * out->stride + x * out->channels, out->channels);
        }
    }
}

// Whether a `cICP` chunk before the image data names Display P3.
static inline int nashi_png_is_display_p3(const unsigned char *bytes, size_t size) {
    size_t offset = 8;
    while (size >= 12 && offset <= size - 12) {
        uint32_t length = nashi_be32(bytes + offset);
        const unsigned char *type = bytes + offset + 4;
        if (length > size - offset - 12 || !memcmp(type, "IDAT", 4)) break;
        if (!memcmp(type, "cICP", 4))
            return length == 4 && !memcmp(type + 4, "\x0c\x0d\x00\x01", 4);
        offset += (size_t)length + 12;
    }
    return 0;
}

// With `partial`, for an 8-bit RGB image without transparency only: it is returned as
// soon as its data begins, with straight alpha and transparent pixels where no row has arrived.
static inline int nashi_source_png(const unsigned char *bytes, size_t size, NashiSourcePixels *out, int straight_alpha,
                                   int partial) {
    out->unsupported_profile = nashi_png_has_icc(bytes, size);
    out->display_p3 = nashi_png_is_display_p3(bytes, size);
    png_structp png = png_create_read_struct(PNG_LIBPNG_VER_STRING, NULL, NULL, NULL);
    if (!png) return 0;
    png_infop info = png_create_info_struct(png);
    NashiPNGInput *input = calloc(1, sizeof(*input));
    if (!info || !input) {
        png_destroy_read_struct(&png, &info, NULL);
        free(input);
        return 0;
    }
    if (setjmp(png_jmpbuf(png))) {
        free(out->pixels);
        out->pixels = NULL;
        free(input);
        png_destroy_read_struct(&png, &info, NULL);
        return 0;
    }
    input->out = out;
    input->info = info;
    input->partial = partial;
    png_set_crc_action(png, PNG_CRC_ERROR_QUIT, PNG_CRC_QUIET_USE);
    png_set_progressive_read_fn(png, input, nashi_png_info, nashi_png_row, NULL);
    png_process_data(png, info, (png_bytep)bytes, size);
    size_t rows = input->received_rows;
    free(input);
    png_destroy_read_struct(&png, &info, NULL);
    if (partial && out->pixels) {
        out->bitmap = 3;
        return 1;
    }
    if (!rows) {
        free(out->pixels);
        out->pixels = NULL;
        return 0;
    }
    // A 16-bit Display P3 image keeps straight alpha (UIGraphicsImageRenderer memo U33).
    if (out->display_p3 && out->depth == 16) straight_alpha = 1;
    // RGB with alpha is premultiplied; gray with alpha retains straight samples (U15, U25).
    if (straight_alpha && (out->bitmap & 31) == 1) {
        out->bitmap = (out->bitmap & ~31u) | 3u;
    } else if ((out->bitmap & 31) == 1) {
        if (out->depth == 8) {
            for (size_t y = 0; y < out->height; ++y) {
                for (size_t x = 0; x < out->width; ++x) {
                    unsigned char *p = out->pixels + y*out->stride + 4*x;
                    for (int c = 0; c < 3; ++c) p[c] = (p[c]*p[3]+127)/255;
                }
            }
        } else {
            for (size_t y = 0; y < out->height; ++y) {
                for (size_t x = 0; x < out->width; ++x) {
                    uint16_t *p = (uint16_t *)(out->pixels + y*out->stride) + 4*x;
                    for (int c = 0; c < 3; ++c) p[c] = ((uint32_t)p[c]*p[3]+32767)/65535;
                }
            }
        }
    }
    return 1;
}

// U29: the PNG row measurements exhibit five-lobe windowed-sinc
// support. Horizontal scaling spans the full source row, while vertical
// scaling advances by the subsample factor.
static inline double nashi_png_sinc(double x) {
    if (x == 0) return 1;
    double angle = x * 3.14159265358979323846;
    return sin(angle) / angle;
}
static inline void nashi_png_scale_axis(const unsigned char *source, unsigned char *dest,
                                        size_t length, size_t output, size_t lines,
                                        size_t sourceStep, size_t sourceLine,
                                        size_t destStep, size_t destLine,
                                        unsigned channels, double scale, double *weights) {
    for (size_t x = 0; x < output; ++x) {
        double center = (x + 0.5) * scale - 0.5;
        long first = (long)ceil(center - 5*scale);
        long last = (long)floor(center + 5*scale);
        double total = 0;
        for (long i = first; i <= last; ++i) {
            double t = (i-center)/scale;
            double value = nashi_png_sinc(t) * nashi_png_sinc(t/5);
            weights[i-first] = value;
            total += value;
        }
        for (size_t y = 0; y < lines; ++y) {
            for (unsigned c = 0; c < channels; ++c) {
                double value = 0;
                for (long i = first; i <= last; ++i) {
                    size_t sourceIndex = i < 0 ? 0 : (size_t)i >= length ? length-1 : (size_t)i;
                    value += source[y*sourceLine+sourceIndex*sourceStep+c] * weights[i-first];
                }
                int sample = (int)floor(value/total + 0.5);
                dest[y*destLine+x*destStep+c] = sample < 0 ? 0 : sample > 255 ? 255 : sample;
            }
        }
    }
}
static inline int nashi_png_subsample(NashiSourcePixels *out, size_t factor) {
    if (factor <= 1 || out->depth != 8 || out->palette_count) return 1;
    size_t width = out->width / factor, height = out->height / factor;
    if (!width || !height) return 1;
    size_t stride = width * out->channels;
    int integralHorizontal = out->width % factor == 0;
    size_t intermediateStride = integralHorizontal ? out->stride : stride;
    size_t intermediateHeight = integralHorizontal ? height : out->height;
    if (intermediateHeight > SIZE_MAX / intermediateStride) return 0;
    double horizontalScale = (double)out->width / width;
    size_t capacity = (size_t)ceil(10 * horizontalScale) + 2;
    double *weights = malloc(capacity * sizeof(*weights));
    unsigned char *intermediate = malloc(intermediateHeight * intermediateStride);
    unsigned char *pixels = malloc(height * stride);
    if (!weights || !intermediate || !pixels) {
        free(weights);
        free(intermediate);
        free(pixels);
        return 0;
    }
    // The U29 impulse rows agree with vertical-first integral reduction
    // and horizontal-first fractional row scaling.
    if (integralHorizontal) {
        nashi_png_scale_axis(out->pixels, intermediate, out->height, height, out->width,
                            out->stride, out->channels, intermediateStride, out->channels,
                            out->channels, factor, weights);
        nashi_png_scale_axis(intermediate, pixels, out->width, width, height,
                            out->channels, intermediateStride, out->channels, stride,
                            out->channels, horizontalScale, weights);
    } else {
        nashi_png_scale_axis(out->pixels, intermediate, out->width, width, out->height,
                            out->channels, out->stride, out->channels, intermediateStride,
                            out->channels, horizontalScale, weights);
        nashi_png_scale_axis(intermediate, pixels, out->height, height, width,
                            intermediateStride, out->channels, stride, out->channels,
                            out->channels, factor, weights);
    }
    free(weights);
    free(intermediate);
    free(out->pixels);
    out->pixels = pixels;
    out->width = width;
    out->height = height;
    out->stride = stride;
    return 1;
}

typedef struct {
    struct jpeg_error_mgr base;
    jmp_buf jump;
    int corrupt;
    int truncated;
    int allow_truncated;
} NashiJPEGError;

static inline void nashi_jpeg_error(j_common_ptr jpeg) {
    NashiJPEGError *error = (NashiJPEGError *)jpeg->err;
    longjmp(error->jump, 1);
}

static inline void nashi_jpeg_message(j_common_ptr jpeg, int level) {
    NashiJPEGError *error = (NashiJPEGError *)jpeg->err;
    if (level >= 0) return;
    if (jpeg->err->msg_code == JWRN_JPEG_EOF) error->truncated = 1;
    else if (!(error->allow_truncated && error->truncated && jpeg->err->msg_code == JWRN_HIT_MARKER))
        error->corrupt = 1;
}

// U24: the observed YCbCr conversion is consistent with seven fractional bits.
static inline unsigned char nashi_jpeg_channel(int y, int contribution) {
    int rounded = contribution + 64;
    int value = y + (rounded >= 0 ? rounded / 128 : -((-rounded + 127) / 128));
    return value < 0 ? 0 : value > 255 ? 255 : (unsigned char)value;
}

// The block-local ringing in U29 is consistent with retaining low DCT
// frequencies and evaluating at the scaled component sample centers.
static inline void nashi_jpeg_basis(double basis[8][8], int n) {
    for (int x = 0; x < n; ++x)
        for (int u = 0; u < n; ++u)
            basis[x][u] = 0.5 * (u ? 1.0 : sqrt(0.5)) * cos((2*x+1)*u*3.14159265358979323846/(2*n));
}
static inline void nashi_jpeg_block(const JCOEF *block, const UINT16 *quant,
                                    const double horizontalBasis[8][8], const double verticalBasis[8][8],
                                    int nx, int ny, unsigned char *pixel, size_t stride,
                                    size_t columns, size_t rows, unsigned pixelStride) {
    double horizontal[8][8] = {{0}};
    for (int v = 0; v < ny; ++v)
        for (int x = 0; x < nx; ++x)
            for (int u = 0; u < nx; ++u)
                horizontal[v][x] += block[v*8+u] * quant[v*8+u] * horizontalBasis[x][u];
    for (size_t y = 0; y < rows; ++y)
        for (size_t x = 0; x < columns; ++x) {
            double value = 128;
            for (int v = 0; v < ny; ++v) value += horizontal[v][x] * verticalBasis[y][v];
            pixel[y*stride + x*pixelStride] =
                value <= 0 ? 0 : value >= 255 ? 255 : (unsigned char)floor(value + 0.5);
        }
}

static inline int nashi_jpeg_dct(j_decompress_ptr jpeg, NashiSourcePixels *out, unsigned factor) {
    jvirt_barray_ptr *coefficients = jpeg_read_coefficients(jpeg);
    if (!coefficients) return 0;
    out->width = jpeg->image_width / factor;
    out->height = jpeg->image_height / factor;
    if (!out->width || !out->height) return 0;
    out->channels = out->gray ? 1 : 4;
    out->depth = 8;
    out->bitmap = out->gray ? 0 : 5;
    out->stride = out->width * out->channels;
    if (out->height > SIZE_MAX / out->stride) return 0;
    out->pixels = calloc(out->height, out->stride);
    if (!out->pixels) return 0;
    for (int c = 0; c < jpeg->num_components; ++c) {
        jpeg_component_info *component = &jpeg->comp_info[c];
        if (!component->quant_table) return 0;
        int nx = 8 * jpeg->max_h_samp_factor / component->h_samp_factor / factor;
        int ny = 8 * jpeg->max_v_samp_factor / component->v_samp_factor / factor;
        double horizontalBasis[8][8] = {{0}}, verticalBasis[8][8] = {{0}};
        nashi_jpeg_basis(horizontalBasis, nx);
        nashi_jpeg_basis(verticalBasis, ny);
        for (size_t y = 0; y < out->height; y += ny) {
            JBLOCKARRAY blockRow = (*jpeg->mem->access_virt_barray)((j_common_ptr)jpeg, coefficients[c], y/ny, 1, FALSE);
            size_t rows = out->height-y < (size_t)ny ? out->height-y : (size_t)ny;
            for (size_t x = 0; x < out->width; x += nx) {
                size_t columns = out->width-x < (size_t)nx ? out->width-x : (size_t)nx;
                nashi_jpeg_block(blockRow[0][x/nx], component->quant_table->quantval,
                    horizontalBasis, verticalBasis, nx, ny,
                    out->pixels + y*out->stride+x*out->channels+c, out->stride,
                    columns, rows, out->channels);
            }
        }
    }
    if (out->gray) return jpeg_finish_decompress(jpeg);
    for (size_t y = 0; y < out->height; ++y)
        for (size_t x = 0; x < out->width; ++x) {
            unsigned char *p = out->pixels + y*out->stride + x*4;
            int luma = p[0], cb = p[1]-128, cr = p[2]-128;
            p[0] = nashi_jpeg_channel(luma, 179*cr);
            p[1] = nashi_jpeg_channel(luma, -44*cb - 91*cr);
            p[2] = nashi_jpeg_channel(luma, 227*cb);
            p[3] = 255;
        }
    return jpeg_finish_decompress(jpeg);
}

static inline int nashi_source_jpeg(const unsigned char *bytes, size_t size, NashiSourcePixels *out, unsigned factor, int allow_truncated) {
    struct jpeg_decompress_struct *jpeg = calloc(1, sizeof(*jpeg));
    if (!jpeg) return 0;
    NashiJPEGError error;
    jpeg->err = jpeg_std_error(&error.base);
    error.base.error_exit = nashi_jpeg_error;
    error.base.emit_message = nashi_jpeg_message;
    error.corrupt = 0;
    error.truncated = 0;
    error.allow_truncated = allow_truncated;
    if (setjmp(error.jump)) {
        jpeg_destroy_decompress(jpeg);
        free(jpeg);
        free(out->pixels);
        out->pixels = NULL;
        return 0;
    }
    jpeg_create_decompress(jpeg);
    jpeg_mem_src(jpeg, bytes, size);
    jpeg_save_markers(jpeg, JPEG_APP0 + 2, 0xffff);
    jpeg_read_header(jpeg, TRUE);
    out->gray = jpeg->jpeg_color_space == JCS_GRAYSCALE;
    out->cmyk = jpeg->jpeg_color_space == JCS_CMYK || jpeg->jpeg_color_space == JCS_YCCK;
    for (jpeg_saved_marker_ptr marker = jpeg->marker_list; marker; marker = marker->next) {
        if (marker->marker == JPEG_APP0 + 2 && marker->data_length >= 12 &&
            !memcmp(marker->data, "ICC_PROFILE", 12)) {
            JOCTET *profile = NULL;
            unsigned length = 0;
            out->unsupported_profile = 1;
            if (jpeg_read_icc_profile(jpeg, &profile, &length) && !out->gray && !out->cmyk) {
                out->display_p3 = nashi_icc_display_p3(profile, length);
                if (out->display_p3 || nashi_icc_srgb(profile, length)) out->unsupported_profile = 0;
            }
            free(profile);
            if (out->unsupported_profile) nashi_jpeg_error((j_common_ptr)jpeg);
            break;
        }
    }
    int ycbcr = jpeg->jpeg_color_space == JCS_YCbCr;
    int fullChroma = ycbcr && jpeg->num_components == 3;
    for (int c = 0; fullChroma && c < jpeg->num_components; ++c)
        fullChroma = jpeg->comp_info[c].h_samp_factor == jpeg->max_h_samp_factor &&
                     jpeg->comp_info[c].v_samp_factor == jpeg->max_v_samp_factor;
    int directDCT = (ycbcr && jpeg->num_components == 3) || (out->gray && jpeg->num_components == 1);
    for (int c = 0; directDCT && c < jpeg->num_components; ++c) {
        int h = jpeg->comp_info[c].h_samp_factor * factor;
        int v = jpeg->comp_info[c].v_samp_factor * factor;
        directDCT = 8 * jpeg->max_h_samp_factor % h == 0 &&
                    8 * jpeg->max_v_samp_factor % v == 0 &&
                    jpeg->max_h_samp_factor <= h && jpeg->max_v_samp_factor <= v;
    }
    if (directDCT && !((fullChroma || out->gray) && factor == 8)) {
        int ok = nashi_jpeg_dct(jpeg, out, factor);
        if (!ok || error.corrupt) nashi_jpeg_error((j_common_ptr)jpeg);
        jpeg_destroy_decompress(jpeg);
        free(jpeg);
        return 1;
    }
    jpeg->out_color_space = out->gray ? JCS_GRAYSCALE : (out->cmyk ? JCS_CMYK : (ycbcr ? JCS_YCbCr : JCS_EXT_RGBA));
    jpeg->scale_num = 1;
    jpeg->scale_denom = factor;
    jpeg_start_decompress(jpeg);
    out->width = jpeg->output_width;
    out->height = jpeg->output_height;
    out->channels = ycbcr ? 4 : jpeg->output_components;
    out->depth = 8;
    out->bitmap = out->gray || out->cmyk ? 0 : 5;
    out->stride = out->width * out->channels;
    if (!out->stride || out->height > SIZE_MAX / out->stride) nashi_jpeg_error((j_common_ptr)jpeg);
    out->pixels = malloc(out->height * out->stride);
    if (!out->pixels) nashi_jpeg_error((j_common_ptr)jpeg);
    while (jpeg->output_scanline < jpeg->output_height) {
        JSAMPROW row = out->pixels + jpeg->output_scanline * out->stride;
        jpeg_read_scanlines(jpeg, &row, 1);
        if (ycbcr) {
            // Expand backwards so the source triples are not overwritten.
            for (size_t x = out->width; x-- > 0;) {
                int y = row[3*x], cb = row[3*x+1] - 128, cr = row[3*x+2] - 128;
                row[4*x] = nashi_jpeg_channel(y, 179*cr);
                row[4*x+1] = nashi_jpeg_channel(y, -44*cb - 91*cr);
                row[4*x+2] = nashi_jpeg_channel(y, 227*cb);
                row[4*x+3] = 255;
            }
        }
    }
    jpeg_finish_decompress(jpeg);
    size_t width = jpeg->image_width / factor, height = jpeg->image_height / factor;
    if (width && height && (width != out->width || height != out->height)) {
        size_t stride = width * out->channels;
        for (size_t y = 0; y < height; ++y)
            memmove(out->pixels + y*stride, out->pixels + y*out->stride, stride);
        out->width = width;
        out->height = height;
        out->stride = stride;
    }
    if (error.corrupt) nashi_jpeg_error((j_common_ptr)jpeg);
    jpeg_destroy_decompress(jpeg);
    free(jpeg);
    return 1;
}

static inline void nashi_jpeg_nothing(j_decompress_ptr jpeg) { (void)jpeg; }
static inline boolean nashi_jpeg_suspend(j_decompress_ptr jpeg) { (void)jpeg; return FALSE; }
static inline void nashi_jpeg_skip(j_decompress_ptr jpeg, long count) {
    if (count <= 0) return;
    size_t skipped = (size_t)count < jpeg->src->bytes_in_buffer ? (size_t)count : jpeg->src->bytes_in_buffer;
    jpeg->src->next_input_byte += skipped;
    jpeg->src->bytes_in_buffer -= skipped;
}

// How many rows of an RGB JPEG's first scan the data holds. Returns 0 before the first
// scan's header is whole, and for other color models and embedded profiles. A file of
// several scans has all its rows once the first scan is whole.
static inline int nashi_jpeg_received(const unsigned char *bytes, size_t size, size_t *width,
                                      size_t *height, size_t *rows, int *empty_scan) {
    struct jpeg_decompress_struct *jpeg = calloc(1, sizeof(*jpeg));
    struct jpeg_source_mgr *source = calloc(1, sizeof(*source));
    NashiJPEGError error;
    unsigned char *row = NULL;
    if (!jpeg || !source) {
        free(jpeg);
        free(source);
        return 0;
    }
    jpeg->err = jpeg_std_error(&error.base);
    error.base.error_exit = nashi_jpeg_error;
    error.base.emit_message = nashi_jpeg_message;
    error.corrupt = 0;
    error.truncated = 0;
    error.allow_truncated = 1;
    volatile int result = 0;
    unsigned char *volatile line = NULL;
    if (!setjmp(error.jump)) {
        jpeg_create_decompress(jpeg);
        source->next_input_byte = bytes;
        source->bytes_in_buffer = size;
        source->init_source = nashi_jpeg_nothing;
        source->fill_input_buffer = nashi_jpeg_suspend;
        source->skip_input_data = nashi_jpeg_skip;
        source->resync_to_restart = jpeg_resync_to_restart;
        source->term_source = nashi_jpeg_nothing;
        jpeg->src = source;
        jpeg_save_markers(jpeg, JPEG_APP0 + 2, 0xffff);
        if (jpeg_read_header(jpeg, TRUE) == JPEG_HEADER_OK &&
            (jpeg->jpeg_color_space == JCS_YCbCr || jpeg->jpeg_color_space == JCS_RGB)) {
            int profile = 0;
            for (jpeg_saved_marker_ptr marker = jpeg->marker_list; marker; marker = marker->next)
                profile |= marker->data_length >= 12 && !memcmp(marker->data, "ICC_PROFILE", 12);
            if (!profile) {
                *width = jpeg->image_width;
                *height = jpeg->image_height;
                *rows = 0;
                *empty_scan = source->bytes_in_buffer == 0;
                result = 1;
                jpeg->do_fancy_upsampling = FALSE;
                jpeg->buffered_image = jpeg_has_multiple_scans(jpeg);
                if (jpeg_start_decompress(jpeg)) {
                    if (jpeg->buffered_image) {
                        int status;
                        do status = jpeg_consume_input(jpeg);
                        while (status != JPEG_SUSPENDED && status != JPEG_REACHED_EOI);
                        if (jpeg->input_scan_number > 1 || status == JPEG_REACHED_EOI) *rows = jpeg->image_height;
                    } else {
                        row = malloc((size_t)jpeg->output_width * jpeg->output_components);
                        line = row;
                        if (row) {
                            JSAMPROW next = row;
                            while (jpeg->output_scanline < jpeg->output_height &&
                                   jpeg_read_scanlines(jpeg, &next, 1) == 1) {}
                            *rows = jpeg->output_scanline;
                        }
                    }
                }
            }
        }
    }
    free(line);
    jpeg_destroy_decompress(jpeg);
    free(jpeg);
    free(source);
    return result;
}

typedef struct {
    unsigned width, height, precision, gray, cmyk, progressive, icc, display_p3;
    unsigned jfif, major, minor, unit, x_density, y_density;
    unsigned char *exif;
    size_t exif_size;
    unsigned char *iptc; // the first APP13 body; the caller frees it like `exif`
    size_t iptc_size;
} NashiJPEGHeader;

// What a JPEG's markers before its first scan say. `exif` is the TIFF structure of the
// first Exif segment; the caller frees it with nashi_source_free.
static inline int nashi_jpeg_header(const unsigned char *bytes, size_t size, NashiJPEGHeader *out) {
    struct jpeg_decompress_struct *jpeg = calloc(1, sizeof(*jpeg));
    if (!jpeg) return 0;
    NashiJPEGError error;
    jpeg->err = jpeg_std_error(&error.base);
    error.base.error_exit = nashi_jpeg_error;
    error.base.emit_message = nashi_jpeg_message;
    error.corrupt = 0;
    error.truncated = 0;
    error.allow_truncated = 0;
    if (setjmp(error.jump)) {
        jpeg_destroy_decompress(jpeg);
        free(jpeg);
        return 0;
    }
    jpeg_create_decompress(jpeg);
    jpeg_mem_src(jpeg, bytes, size);
    jpeg_save_markers(jpeg, JPEG_APP0+1, 0xffff);
    jpeg_save_markers(jpeg, JPEG_APP0+2, 0xffff);
    jpeg_save_markers(jpeg, JPEG_APP0+13, 0xffff);
    jpeg_read_header(jpeg, TRUE);
    out->width = jpeg->image_width;
    out->height = jpeg->image_height;
    out->precision = jpeg->data_precision;
    out->gray = jpeg->jpeg_color_space == JCS_GRAYSCALE;
    out->cmyk = jpeg->jpeg_color_space == JCS_CMYK || jpeg->jpeg_color_space == JCS_YCCK;
    out->progressive = jpeg->progressive_mode != 0;
    out->jfif = jpeg->saw_JFIF_marker != 0;
    out->major = jpeg->JFIF_major_version;
    out->minor = jpeg->JFIF_minor_version;
    out->unit = jpeg->density_unit;
    out->x_density = jpeg->X_density;
    out->y_density = jpeg->Y_density;
    for (jpeg_saved_marker_ptr marker = jpeg->marker_list; marker; marker = marker->next) {
        if (marker->marker == JPEG_APP0+2 && marker->data_length >= 12 &&
            !memcmp(marker->data, "ICC_PROFILE", 12)) {
            out->icc = 1;
        } else if (!out->iptc && marker->marker == JPEG_APP0+13 && marker->data_length > 0) {
            out->iptc = malloc(marker->data_length);
            if (!out->iptc) nashi_jpeg_error((j_common_ptr)jpeg);
            out->iptc_size = marker->data_length;
            memcpy(out->iptc, marker->data, out->iptc_size);
        } else if (!out->exif && marker->marker == JPEG_APP0+1 && marker->data_length > 6 &&
                   !memcmp(marker->data, "Exif\0\0", 6)) {
            out->exif = malloc(marker->data_length-6);
            if (!out->exif) nashi_jpeg_error((j_common_ptr)jpeg);
            out->exif_size = marker->data_length-6;
            memcpy(out->exif, marker->data+6, out->exif_size);
        }
    }
    JOCTET *profile = NULL;
    unsigned length = 0;
    if (out->icc && jpeg_read_icc_profile(jpeg, &profile, &length))
        out->display_p3 = nashi_icc_display_p3(profile, length);
    free(profile);
    jpeg_destroy_decompress(jpeg);
    free(jpeg);
    return 1;
}

// A compressed PNG text, or NULL if it is damaged or longer than `limit`.
// The caller frees it with nashi_source_free.
static inline unsigned char *nashi_inflate(const unsigned char *bytes, size_t size, size_t limit,
                                           size_t *length) {
    unsigned char *result = malloc(limit);
    uLongf written = limit;
    if (!result || uncompress(result, &written, bytes, size) != Z_OK) {
        free(result);
        return NULL;
    }
    *length = written;
    return result;
}

// Encoders for UIKit's PNG and JPEG data. Pixels are tightly packed rows of
// `channels` samples; the caller frees the returned buffer.
typedef struct {
    unsigned char *bytes;
    size_t size, capacity;
} NashiEncodedBytes;

static inline void nashi_png_append(png_structp png, png_bytep data, size_t length) {
    NashiEncodedBytes *output = (NashiEncodedBytes *)png_get_io_ptr(png);
    if (length > output->capacity - output->size) {
        if (length > SIZE_MAX / 2 - output->size) png_error(png, "size");
        size_t capacity = (output->size + length) * 2;
        unsigned char *grown = (unsigned char *)realloc(output->bytes, capacity);
        if (!grown) png_error(png, "memory");
        output->bytes = grown;
        output->capacity = capacity;
    }
    memcpy(output->bytes + output->size, data, length);
    output->size += length;
}

// 16-bit samples are big-endian. `display_p3` tags the file with a `cICP` chunk.
static inline unsigned char *nashi_encode_png(const unsigned char *pixels, size_t width, size_t height,
                                              unsigned channels, unsigned depth, int display_p3, size_t *size) {
    if (width > PNG_UINT_31_MAX || height > PNG_UINT_31_MAX) return NULL;
    png_structp png = png_create_write_struct(PNG_LIBPNG_VER_STRING, NULL, NULL, NULL);
    png_infop info = png ? png_create_info_struct(png) : NULL;
    NashiEncodedBytes *output = (NashiEncodedBytes *)calloc(1, sizeof *output);
    if (!info || !output) {
        png_destroy_write_struct(&png, &info);
        free(output);
        return NULL;
    }
    if (setjmp(png_jmpbuf(png))) {
        png_destroy_write_struct(&png, &info);
        free(output->bytes);
        free(output);
        return NULL;
    }
    png_set_write_fn(png, output, nashi_png_append, NULL);
    int type = channels == 4 ? PNG_COLOR_TYPE_RGB_ALPHA : channels == 3 ? PNG_COLOR_TYPE_RGB
        : channels == 2 ? PNG_COLOR_TYPE_GRAY_ALPHA : PNG_COLOR_TYPE_GRAY;
    png_set_IHDR(png, info, (png_uint_32)width, (png_uint_32)height, (int)depth, type, PNG_INTERLACE_NONE,
                 PNG_COMPRESSION_TYPE_DEFAULT, PNG_FILTER_TYPE_DEFAULT);
    if (channels < 3) png_set_gAMA_fixed(png, info, 45455);
    else if (!display_p3) png_set_sRGB(png, info, PNG_sRGB_INTENT_PERCEPTUAL);
    png_write_info(png, info);
    // PNG (Third Edition) cICP: P3-D65 primaries, sRGB transfer, RGB, full range.
    if (display_p3) png_write_chunk(png, (png_const_bytep)"cICP", (png_const_bytep)"\x0c\x0d\x00\x01", 4);
    for (size_t y = 0; y < height; ++y) png_write_row(png, pixels + y * width * channels * (depth / 8));
    png_write_end(png, info);
    png_destroy_write_struct(&png, &info);
    unsigned char *bytes = output->bytes;
    *size = output->size;
    free(output);
    return bytes;
}

typedef struct {
    struct jpeg_error_mgr base;
    jmp_buf jump;
} NashiEncodeError;

static inline void nashi_encode_jpeg_exit(j_common_ptr jpeg) {
    longjmp(((NashiEncodeError *)jpeg->err)->jump, 1);
}

typedef struct {
    struct jpeg_compress_struct jpeg;
    NashiEncodeError error;
    unsigned char *bytes;
    unsigned long size;
} NashiJpegEncoder;

// `quality` is libjpeg's 1-100; `full_chroma` keeps 4:4:4 sampling.
static inline unsigned char *nashi_encode_jpeg(const unsigned char *pixels, size_t width, size_t height,
                                               unsigned channels, int quality, int full_chroma, size_t *size) {
    if (width > 65500 || height > 65500) return NULL;
    NashiJpegEncoder *encoder = (NashiJpegEncoder *)calloc(1, sizeof *encoder);
    if (!encoder) return NULL;
    j_compress_ptr jpeg = &encoder->jpeg;
    jpeg->err = jpeg_std_error(&encoder->error.base);
    encoder->error.base.error_exit = nashi_encode_jpeg_exit;
    if (setjmp(encoder->error.jump)) {
        jpeg_destroy_compress(jpeg);
        free(encoder->bytes);
        free(encoder);
        return NULL;
    }
    jpeg_create_compress(jpeg);
    jpeg_mem_dest(jpeg, &encoder->bytes, &encoder->size);
    jpeg->image_width = (JDIMENSION)width;
    jpeg->image_height = (JDIMENSION)height;
    jpeg->input_components = (int)channels;
    jpeg->in_color_space = channels == 1 ? JCS_GRAYSCALE : JCS_RGB;
    jpeg_set_defaults(jpeg);
    jpeg_set_quality(jpeg, quality, TRUE);
    if (full_chroma) {
        jpeg->comp_info[0].h_samp_factor = 1;
        jpeg->comp_info[0].v_samp_factor = 1;
    }
    jpeg_start_compress(jpeg, TRUE);
    while (jpeg->next_scanline < jpeg->image_height) {
        JSAMPROW row = (JSAMPROW)(pixels + (size_t)jpeg->next_scanline * width * channels);
        jpeg_write_scanlines(jpeg, &row, 1);
    }
    jpeg_finish_compress(jpeg);
    jpeg_destroy_compress(jpeg);
    unsigned char *bytes = encoder->bytes;
    *size = (size_t)encoder->size;
    free(encoder);
    return bytes;
}
