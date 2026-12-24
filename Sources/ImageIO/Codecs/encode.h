// SPDX-License-Identifier: Apache-2.0
// PNG and JPEG encoding to memory for CGImageDestination, by libpng and libjpeg-turbo.
#include <stdio.h>
#include <jpeglib.h>
#include <png.h>
#include <setjmp.h>
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    unsigned char *bytes;
    size_t size, capacity;
} NashiEncoded;

typedef struct {
    const char *keyword;
    const char *text;
    int utf8;
} NashiPNGText;

typedef struct {
    int gray, alpha, depth, filters, interlace; /* depth 1: one byte of 0 or 1 per sample */
    int display_p3;             /* a cICP chunk naming Display P3 */
    int srgb_intent;            /* negative: no sRGB chunk */
    int plain_srgb;             /* an sRGB chunk without gAMA and cHRM */
    double gamma;               /* zero: no gAMA chunk */
    const double *chromaticity; /* eight values, or NULL for none */
    uint32_t pixels_per_meter_x, pixels_per_meter_y; /* zero: no pHYs chunk */
    const NashiPNGText *texts;
    int text_count;
    const unsigned char *exif;
    size_t exif_size;
} NashiPNGOptions;

static inline void nashi_encoded_free(NashiEncoded *out) {
    free(out->bytes);
    out->bytes = NULL;
    out->size = out->capacity = 0;
}

static inline void nashi_png_write(png_structp png, png_bytep bytes, size_t length) {
    NashiEncoded *out = png_get_io_ptr(png);
    if (length > SIZE_MAX / 2 - out->size) png_error(png, "oversized PNG");
    if (out->size + length > out->capacity) {
        size_t capacity = (out->size + length) * 2;
        unsigned char *grown = realloc(out->bytes, capacity);
        if (!grown) png_error(png, "allocation failed");
        out->bytes = grown;
        out->capacity = capacity;
    }
    memcpy(out->bytes + out->size, bytes, length);
    out->size += length;
}

static inline void nashi_png_flush(png_structp png) { (void)png; }

/* Rows are packed; samples of 16 bits are big-endian. Returns 0 on failure. */
static inline int nashi_destination_png(const unsigned char *pixels, uint32_t width, uint32_t height,
                                   const NashiPNGOptions *options, NashiEncoded *out) {
    png_structp png = png_create_write_struct(PNG_LIBPNG_VER_STRING, NULL, NULL, NULL);
    if (!png) return 0;
    png_infop info = png_create_info_struct(png);
    png_text *texts = calloc(options->text_count ? options->text_count : 1, sizeof(*texts));
    if (!info || !texts) {
        png_destroy_write_struct(&png, &info);
        free(texts);
        return 0;
    }
    if (setjmp(png_jmpbuf(png))) {
        png_destroy_write_struct(&png, &info);
        free(texts);
        nashi_encoded_free(out);
        return 0;
    }
    png_set_write_fn(png, out, nashi_png_write, nashi_png_flush);
    int color = options->gray ? (options->alpha ? PNG_COLOR_TYPE_GRAY_ALPHA : PNG_COLOR_TYPE_GRAY)
                              : (options->alpha ? PNG_COLOR_TYPE_RGB_ALPHA : PNG_COLOR_TYPE_RGB);
    png_set_IHDR(png, info, width, height, options->depth, color,
                 options->interlace ? PNG_INTERLACE_ADAM7 : PNG_INTERLACE_NONE,
                 PNG_COMPRESSION_TYPE_DEFAULT, PNG_FILTER_TYPE_DEFAULT);
    if (options->filters) png_set_filter(png, PNG_FILTER_TYPE_BASE, options->filters);
    if (options->srgb_intent >= 0) {
        if (options->plain_srgb) png_set_sRGB(png, info, options->srgb_intent);
        else png_set_sRGB_gAMA_and_cHRM(png, info, options->srgb_intent);
    }
    if (options->gamma > 0) png_set_gAMA(png, info, options->gamma);
    if (options->chromaticity) {
        const double *c = options->chromaticity;
        png_set_cHRM(png, info, c[0], c[1], c[2], c[3], c[4], c[5], c[6], c[7]);
    }
    if (options->pixels_per_meter_x && options->pixels_per_meter_y)
        png_set_pHYs(png, info, options->pixels_per_meter_x, options->pixels_per_meter_y,
                     PNG_RESOLUTION_METER);
    for (int i = 0; i < options->text_count; ++i) {
        texts[i].compression = options->texts[i].utf8 ? PNG_ITXT_COMPRESSION_NONE : PNG_TEXT_COMPRESSION_NONE;
        texts[i].key = (png_charp)options->texts[i].keyword;
        texts[i].text = (png_charp)options->texts[i].text;
    }
    if (options->text_count) png_set_text(png, info, texts, options->text_count);
    if (options->exif_size)
        png_set_eXIf_1(png, info, (png_uint_32)options->exif_size, (png_bytep)options->exif);
    png_write_info(png, info);
    /* PNG (Third Edition) cICP: P3-D65 primaries, sRGB transfer, RGB, full range. */
    if (options->display_p3)
        png_write_chunk(png, (png_const_bytep)"cICP", (png_const_bytep)"\x0c\x0d\x00\x01", 4);
    if (options->depth == 1) png_set_packing(png);
    int passes = png_set_interlace_handling(png);
    size_t stride = options->depth == 1 ? width : png_get_rowbytes(png, info);
    for (int pass = 0; pass < passes; ++pass)
        for (uint32_t y = 0; y < height; ++y) png_write_row(png, pixels + (size_t)y * stride);
    png_write_end(png, info);
    png_destroy_write_struct(&png, &info);
    free(texts);
    return 1;
}

typedef struct {
    double quality; /* 0...1 */
    int progressive;
    unsigned density_x, density_y;
    const unsigned char *exif; /* the APP1 body, or NULL */
    size_t exif_size;
    const unsigned char *iptc; /* the APP13 body, or NULL */
    size_t iptc_size;
    const unsigned char *icc; /* a color profile, or NULL */
    size_t icc_size;
} NashiJPEGOptions;

typedef struct {
    struct jpeg_error_mgr base;
    jmp_buf jump;
} NashiJPEGEncodeError;

static inline void nashi_jpeg_encode_error(j_common_ptr jpeg) {
    longjmp(((NashiJPEGEncodeError *)jpeg->err)->jump, 1);
}

static inline void nashi_jpeg_encode_message(j_common_ptr jpeg, int level) {
    (void)jpeg;
    (void)level;
}

/* The oracle's tables at quality 0 (luminance, chrominance), in natural order. Below 0.995 an entry of
 * a gray or RGB file at quality q is that entry over 1 + 32q^3, rounded; a CMYK file takes the
 * percentages of nashi_jpeg_cmyk_steps instead. From 0.995 all are 1 and nothing is subsampled
 * (Tests/JPEGTablesApp/recorded-launch.json). */
static const unsigned char nashi_jpeg_tables[2][64] = {
    { 28,  28,  28,  48,  68,  92, 116, 140,
      28,  28,  28,  48,  68,  92, 116, 140,
      28,  28,  48,  68,  92, 116, 140, 168,
      48,  48,  68,  92, 116, 140, 168, 196,
      68,  68,  92, 116, 140, 168, 196, 220,
      92,  92, 116, 140, 168, 196, 220, 220,
     116, 116, 140, 168, 196, 220, 220, 220,
     140, 140, 168, 196, 220, 220, 220, 220},
    { 34,  36,  56,  96, 230, 230, 230, 230,
      36,  52,  52, 156, 230, 230, 230, 230,
      56,  52, 128, 230, 230, 230, 230, 230,
      96, 156, 230, 230, 230, 230, 230, 230,
     230, 230, 230, 230, 230, 230, 230, 230,
     230, 230, 230, 230, 230, 230, 230, 230,
     230, 230, 230, 230, 230, 230, 230, 230,
     230, 230, 230, 230, 230, 230, 230, 230},
};

/* From the quality of `hundredths` / 100 on, a CMYK file's entries are the entries at quality 0 times
 * `half_percents` / 200, rounded. Recorded at every hundredth (Tests/JPEGTablesApp). */
static const struct {
    unsigned char hundredths, half_percents;
} nashi_jpeg_cmyk_steps[] = {
    {0, 200}, {11, 192}, {14, 185}, {16, 178}, {18, 172}, {19, 166}, {20, 161}, {21, 156}, {22, 151},
    {23, 147}, {24, 138}, {25, 135}, {26, 128}, {27, 125}, {28, 119}, {29, 113}, {30, 108}, {31, 104},
    {32, 98}, {33, 94}, {34, 90}, {35, 86}, {36, 82}, {37, 78}, {38, 74}, {39, 70}, {40, 66},
    {41, 64}, {42, 60}, {43, 58}, {44, 54}, {45, 52}, {46, 50}, {47, 48}, {48, 46}, {49, 42},
    {50, 40}, {52, 38}, {53, 36}, {54, 34}, {55, 32}, {57, 30}, {58, 28}, {60, 26}, {62, 24},
    {64, 22}, {66, 20}, {69, 18}, {72, 16}, {75, 14}, {79, 12}, {85, 10}, {91, 8},
};

static inline void nashi_jpeg_quality(struct jpeg_compress_struct *jpeg, double quality) {
    int finest = quality >= 0.995;
    int cmyk = jpeg->num_components == 4;
    double divisor = 1 + 32 * quality * quality * quality;
    unsigned half_percents = 0;
    for (size_t s = 0; s < sizeof(nashi_jpeg_cmyk_steps) / sizeof(*nashi_jpeg_cmyk_steps); ++s)
        if (quality >= nashi_jpeg_cmyk_steps[s].hundredths / 100.0)
            half_percents = nashi_jpeg_cmyk_steps[s].half_percents;
    for (int t = 0; t < 2; ++t) {
        unsigned table[64];
        for (int i = 0; i < 64; ++i) {
            unsigned base = nashi_jpeg_tables[t][i];
            table[i] = finest ? 1
                : cmyk ? (base * half_percents + 100) / 200
                : (unsigned)(base / divisor + 0.5);
        }
        jpeg_add_quant_table(jpeg, t, table, 100, TRUE); /* 100 percent: as given */
    }
    /* A CMYK file numbers its components 1 to 4, and the last three take the second table
     * (conformance/goldens/ImageIO/ImageDestination/jpeg_tables_cmyk_and_thumbnail.json). */
    if (cmyk)
        for (int c = 0; c < 4; ++c) {
            jpeg->comp_info[c].component_id = c + 1;
            jpeg->comp_info[c].quant_tbl_no = c > 0;
        }
    if (finest)
        for (int c = 0; c < jpeg->num_components; ++c)
            jpeg->comp_info[c].h_samp_factor = jpeg->comp_info[c].v_samp_factor = 1;
}

/* `components` is 1 (gray), 3 (RGB) or 4 (CMYK, stored inverted as Adobe's marker says). */
static inline int nashi_destination_jpeg(const unsigned char *pixels, uint32_t width, uint32_t height,
                                    int components, const NashiJPEGOptions *options,
                                    NashiEncoded *out) {
    struct jpeg_compress_struct *jpeg = calloc(1, sizeof(*jpeg));
    unsigned char **buffer = calloc(1, sizeof(*buffer));
    unsigned long *size = calloc(1, sizeof(*size));
    if (!jpeg || !buffer || !size) {
        free(jpeg);
        free(buffer);
        free(size);
        return 0;
    }
    NashiJPEGEncodeError error;
    jpeg->err = jpeg_std_error(&error.base);
    error.base.error_exit = nashi_jpeg_encode_error;
    error.base.emit_message = nashi_jpeg_encode_message;
    if (setjmp(error.jump)) {
        jpeg_destroy_compress(jpeg);
        free(*buffer);
        free(jpeg);
        free(buffer);
        free(size);
        return 0;
    }
    jpeg_create_compress(jpeg);
    jpeg_mem_dest(jpeg, buffer, size);
    jpeg->image_width = width;
    jpeg->image_height = height;
    jpeg->input_components = components;
    jpeg->in_color_space = components == 1 ? JCS_GRAYSCALE : components == 4 ? JCS_CMYK : JCS_RGB;
    jpeg_set_defaults(jpeg);
    nashi_jpeg_quality(jpeg, options->quality);
    if (components != 4) {
        jpeg->JFIF_major_version = 1;
        jpeg->JFIF_minor_version = 1;
        jpeg->density_unit = 0;
        jpeg->X_density = (UINT16)options->density_x;
        jpeg->Y_density = (UINT16)options->density_y;
    }
    if (options->progressive) jpeg_simple_progression(jpeg);
    jpeg_start_compress(jpeg, TRUE);
    if (options->exif_size)
        jpeg_write_marker(jpeg, JPEG_APP0 + 1, options->exif, (unsigned)options->exif_size);
    if (options->icc_size)
        jpeg_write_icc_profile(jpeg, options->icc, (unsigned)options->icc_size);
    if (options->iptc_size)
        jpeg_write_marker(jpeg, JPEG_APP0 + 13, options->iptc, (unsigned)options->iptc_size);
    while (jpeg->next_scanline < jpeg->image_height) {
        JSAMPROW row = (JSAMPROW)(pixels + (size_t)jpeg->next_scanline * width * components);
        jpeg_write_scanlines(jpeg, &row, 1);
    }
    jpeg_finish_compress(jpeg);
    jpeg_destroy_compress(jpeg);
    out->bytes = *buffer;
    out->size = out->capacity = *size;
    free(jpeg);
    free(buffer);
    free(size);
    return 1;
}

/* The coefficients of `source` under the density and markers of `options`. Returns 0 on failure. */
static inline int nashi_transcode_jpeg(const unsigned char *source, size_t source_size,
                                       const NashiJPEGOptions *options, NashiEncoded *out) {
    struct jpeg_decompress_struct *input = calloc(1, sizeof(*input));
    struct jpeg_compress_struct *jpeg = calloc(1, sizeof(*jpeg));
    unsigned char **buffer = calloc(1, sizeof(*buffer));
    unsigned long *size = calloc(1, sizeof(*size));
    if (!input || !jpeg || !buffer || !size) {
        free(input);
        free(jpeg);
        free(buffer);
        free(size);
        return 0;
    }
    NashiJPEGEncodeError error;
    input->err = jpeg->err = jpeg_std_error(&error.base);
    error.base.error_exit = nashi_jpeg_encode_error;
    error.base.emit_message = nashi_jpeg_encode_message;
    if (setjmp(error.jump)) {
        jpeg_destroy_compress(jpeg);
        jpeg_destroy_decompress(input);
        free(*buffer);
        free(input);
        free(jpeg);
        free(buffer);
        free(size);
        return 0;
    }
    jpeg_create_decompress(input);
    jpeg_create_compress(jpeg);
    jpeg_mem_src(input, source, source_size);
    jpeg_save_markers(input, JPEG_APP0 + 2, 0xffff); /* the color profile */
    jpeg_read_header(input, TRUE);
    jvirt_barray_ptr *coefficients = jpeg_read_coefficients(input);
    jpeg_mem_dest(jpeg, buffer, size);
    jpeg_copy_critical_parameters(input, jpeg);
    jpeg->JFIF_major_version = 1;
    jpeg->JFIF_minor_version = 1;
    jpeg->density_unit = 0;
    jpeg->X_density = (UINT16)options->density_x;
    jpeg->Y_density = (UINT16)options->density_y;
    if (options->progressive) jpeg_simple_progression(jpeg);
    jpeg_write_coefficients(jpeg, coefficients);
    if (options->exif_size)
        jpeg_write_marker(jpeg, JPEG_APP0 + 1, options->exif, (unsigned)options->exif_size);
    for (jpeg_saved_marker_ptr marker = input->marker_list; marker; marker = marker->next)
        jpeg_write_marker(jpeg, marker->marker, marker->data, marker->data_length);
    if (options->iptc_size)
        jpeg_write_marker(jpeg, JPEG_APP0 + 13, options->iptc, (unsigned)options->iptc_size);
    jpeg_finish_compress(jpeg);
    jpeg_finish_decompress(input);
    jpeg_destroy_compress(jpeg);
    jpeg_destroy_decompress(input);
    out->bytes = *buffer;
    out->size = out->capacity = *size;
    free(input);
    free(jpeg);
    free(buffer);
    free(size);
    return 1;
}
