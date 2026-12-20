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

typedef struct {
    unsigned char *pixels;
    size_t width, height, stride;
    unsigned depth, channels, gray, bitmap;
    unsigned cmyk, palette_count;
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

static inline int nashi_source_png(const unsigned char *bytes, size_t size, NashiSourcePixels *out) {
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
    if ((out->bitmap & 31) == 1) {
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

static inline int nashi_source_jpeg(const unsigned char *bytes, size_t size, NashiSourcePixels *out) {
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
    jpeg->out_color_space = out->gray ? JCS_GRAYSCALE : (out->cmyk ? JCS_CMYK : JCS_EXT_RGBA);
    jpeg_start_decompress(jpeg);
    out->width = jpeg->output_width;
    out->height = jpeg->output_height;
    out->channels = jpeg->output_components;
    out->depth = 8;
    out->bitmap = out->gray || out->cmyk ? 0 : 5;
    out->stride = out->width * out->channels;
    if (!out->stride || out->height > SIZE_MAX / out->stride) nashi_jpeg_error((j_common_ptr)jpeg);
    out->pixels = malloc(out->height * out->stride);
    if (!out->pixels) nashi_jpeg_error((j_common_ptr)jpeg);
    while (jpeg->output_scanline < jpeg->output_height) {
        JSAMPROW row = out->pixels + jpeg->output_scanline * out->stride;
        jpeg_read_scanlines(jpeg, &row, 1);
    }
    jpeg_finish_decompress(jpeg);
    if (error.corrupt) nashi_jpeg_error((j_common_ptr)jpeg);
    jpeg_destroy_decompress(jpeg);
    free(jpeg);
    return 1;
}
