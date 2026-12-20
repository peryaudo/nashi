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
    unsigned cmyk, cmyk_inverted, palette_count;
    unsigned char palette[768];
} NashiSourcePixels;

static inline void nashi_source_free(void *pixels) { free(pixels); }
static inline uint32_t nashi_png_chunk_crc(const unsigned char *bytes, size_t size) {
    return (uint32_t)crc32_z(0, bytes, size);
}

typedef struct {
    NashiSourcePixels *out;
    size_t received_rows;
} NashiPNGInput;

static inline void nashi_png_info(png_structp png, png_infop info) {
    NashiPNGInput *input = png_get_progressive_ptr(png);
    NashiSourcePixels *out = input->out;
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
    }
}

static inline int nashi_source_png(const unsigned char *bytes, size_t size, NashiSourcePixels *out, int straight_alpha) {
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
    png_set_crc_action(png, PNG_CRC_ERROR_QUIT, PNG_CRC_QUIET_USE);
    png_set_progressive_read_fn(png, input, nashi_png_info, nashi_png_row, NULL);
    png_process_data(png, info, (png_bytep)bytes, size);
    size_t rows = input->received_rows;
    free(input);
    png_destroy_read_struct(&png, &info, NULL);
    if (!rows) {
        free(out->pixels);
        out->pixels = NULL;
        return 0;
    }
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
} NashiJPEGError;

static inline void nashi_jpeg_error(j_common_ptr jpeg) {
    NashiJPEGError *error = (NashiJPEGError *)jpeg->err;
    longjmp(error->jump, 1);
}

static inline void nashi_jpeg_message(j_common_ptr jpeg, int level) {
    NashiJPEGError *error = (NashiJPEGError *)jpeg->err;
    if (level < 0 && jpeg->err->msg_code != JWRN_JPEG_EOF) error->corrupt = 1;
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

static inline int nashi_source_jpeg(const unsigned char *bytes, size_t size, NashiSourcePixels *out, unsigned factor) {
    struct jpeg_decompress_struct *jpeg = calloc(1, sizeof(*jpeg));
    if (!jpeg) return 0;
    NashiJPEGError error;
    jpeg->err = jpeg_std_error(&error.base);
    error.base.error_exit = nashi_jpeg_error;
    error.base.emit_message = nashi_jpeg_message;
    error.corrupt = 0;
    if (setjmp(error.jump)) {
        jpeg_destroy_decompress(jpeg);
        free(jpeg);
        free(out->pixels);
        out->pixels = NULL;
        return 0;
    }
    jpeg_create_decompress(jpeg);
    jpeg_mem_src(jpeg, bytes, size);
    jpeg_read_header(jpeg, TRUE);
    out->gray = jpeg->jpeg_color_space == JCS_GRAYSCALE;
    out->cmyk = jpeg->jpeg_color_space == JCS_CMYK || jpeg->jpeg_color_space == JCS_YCCK;
    // The Adobe CMYK fixture's provider retains complemented components (U24).
    out->cmyk_inverted = out->cmyk && jpeg->saw_Adobe_marker;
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
