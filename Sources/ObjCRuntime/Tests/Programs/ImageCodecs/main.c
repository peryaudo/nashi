// SPDX-License-Identifier: Apache-2.0
#include "shim.h"
#include <assert.h>
#include <stdlib.h>
#include <string.h>

// Original 2 by 2 flat RGB (32, 96, 160) fixtures generated with Pillow.
static const unsigned char jpeg[] = {
    0xff, 0xd8, 0xff, 0xe0, 0x00, 0x10, 0x4a, 0x46, 0x49, 0x46, 0x00, 0x01,
    0x01, 0x00, 0x00, 0x01, 0x00, 0x01, 0x00, 0x00, 0xff, 0xdb, 0x00, 0x43,
    0x00, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0xff, 0xdb, 0x00, 0x43, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01, 0x01,
    0x01, 0x01, 0xff, 0xc0, 0x00, 0x11, 0x08, 0x00, 0x02, 0x00, 0x02, 0x03,
    0x01, 0x11, 0x00, 0x02, 0x11, 0x01, 0x03, 0x11, 0x01, 0xff, 0xc4, 0x00,
    0x14, 0x00, 0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x09, 0xff, 0xc4, 0x00, 0x14, 0x10,
    0x01, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0xff, 0xc4, 0x00, 0x14, 0x01, 0x01, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x09, 0xff, 0xc4, 0x00, 0x14, 0x11, 0x01, 0x00, 0x00, 0x00,
    0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0xff, 0xda, 0x00, 0x0c, 0x03, 0x01, 0x00, 0x02, 0x11, 0x03, 0x11,
    0x00, 0x3f, 0x00, 0x27, 0xca, 0xc0, 0xd7, 0x7f, 0xff, 0xd9,
};

static const unsigned char gif[] = {
    0x47, 0x49, 0x46, 0x38, 0x37, 0x61, 0x02, 0x00, 0x02, 0x00, 0x81, 0x00,
    0x00, 0x20, 0x60, 0xa0, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00,
    0x00, 0x2c, 0x00, 0x00, 0x00, 0x00, 0x02, 0x00, 0x02, 0x00, 0x00, 0x08,
    0x06, 0x00, 0x01, 0x08, 0x04, 0x10, 0x10, 0x00, 0x3b,
};

static const unsigned char webp[] = {
    0x52, 0x49, 0x46, 0x46, 0x1e, 0x00, 0x00, 0x00, 0x57, 0x45, 0x42, 0x50,
    0x56, 0x50, 0x38, 0x4c, 0x11, 0x00, 0x00, 0x00, 0x2f, 0x01, 0x40, 0x00,
    0x00, 0x07, 0x50, 0xb0, 0x82, 0x14, 0xb4, 0xff, 0x81, 0x88, 0xe8, 0x7f,
    0x00, 0x00,
};

static const unsigned char color[] = {32, 96, 160};

static void check_rgb(const unsigned char *pixels, size_t count, int tolerance) {
    for (size_t i = 0; i < count; ++i) {
        assert(abs((int)pixels[i] - color[i % 3]) <= tolerance);
    }
}

static void decode_jpeg(const unsigned char *bytes, unsigned long size) {
    struct jpeg_decompress_struct decoder;
    struct jpeg_error_mgr errors;
    decoder.err = jpeg_std_error(&errors);
    jpeg_create_decompress(&decoder);
    jpeg_mem_src(&decoder, bytes, size);
    assert(jpeg_read_header(&decoder, TRUE) == JPEG_HEADER_OK);
    decoder.out_color_space = JCS_RGB;
    assert(jpeg_start_decompress(&decoder));
    assert(decoder.output_width == 2 && decoder.output_height == 2);
    assert(decoder.output_components == 3);
    unsigned char pixels[12];
    for (size_t y = 0; y < 2; ++y) {
        JSAMPROW row = pixels + y * 6;
        assert(jpeg_read_scanlines(&decoder, &row, 1) == 1);
    }
    assert(jpeg_finish_decompress(&decoder));
    jpeg_destroy_decompress(&decoder);
    // JPEG is lossy: allow two levels per 8-bit channel on this flat color.
    check_rgb(pixels, sizeof(pixels), 2);
}

static void encode_jpeg(void) {
    struct jpeg_compress_struct encoder;
    struct jpeg_error_mgr errors;
    encoder.err = jpeg_std_error(&errors);
    jpeg_create_compress(&encoder);
    unsigned char *bytes = NULL;
    unsigned long size = 0;
    jpeg_mem_dest(&encoder, &bytes, &size);
    encoder.image_width = 2;
    encoder.image_height = 2;
    encoder.input_components = 3;
    encoder.in_color_space = JCS_RGB;
    jpeg_set_defaults(&encoder);
    jpeg_set_quality(&encoder, 100, TRUE);
    jpeg_start_compress(&encoder, TRUE);
    unsigned char pixels[] = {32, 96, 160, 32, 96, 160};
    for (size_t y = 0; y < 2; ++y) {
        JSAMPROW row = pixels;
        assert(jpeg_write_scanlines(&encoder, &row, 1) == 1);
    }
    jpeg_finish_compress(&encoder);
    jpeg_destroy_compress(&encoder);
    assert(bytes != NULL && size > 0);
    decode_jpeg(bytes, size);
    free(bytes);
}

// Noise, so that another inverse transform or color conversion than the library's shows.
static void full_size_is_the_librarys(int gray, int chroma_factor) {
    enum { width = 33, height = 17 };
    struct jpeg_compress_struct encoder;
    struct jpeg_error_mgr errors;
    encoder.err = jpeg_std_error(&errors);
    jpeg_create_compress(&encoder);
    unsigned char *bytes = NULL;
    unsigned long size = 0;
    jpeg_mem_dest(&encoder, &bytes, &size);
    encoder.image_width = width;
    encoder.image_height = height;
    encoder.input_components = gray ? 1 : 3;
    encoder.in_color_space = gray ? JCS_GRAYSCALE : JCS_RGB;
    jpeg_set_defaults(&encoder);
    jpeg_set_quality(&encoder, 90, TRUE);
    if (!gray) {
        encoder.comp_info[0].h_samp_factor = chroma_factor;
        encoder.comp_info[0].v_samp_factor = chroma_factor;
    }
    jpeg_start_compress(&encoder, TRUE);
    unsigned char line[width * 3];
    unsigned seed = 1;
    for (size_t y = 0; y < height; ++y) {
        for (size_t x = 0; x < sizeof(line); ++x) {
            seed = seed * 1103515245u + 12345u;
            line[x] = (unsigned char)(seed >> 16);
        }
        JSAMPROW row = line;
        assert(jpeg_write_scanlines(&encoder, &row, 1) == 1);
    }
    jpeg_finish_compress(&encoder);
    jpeg_destroy_compress(&encoder);

    struct jpeg_decompress_struct decoder;
    decoder.err = jpeg_std_error(&errors);
    jpeg_create_decompress(&decoder);
    jpeg_mem_src(&decoder, bytes, size);
    assert(jpeg_read_header(&decoder, TRUE) == JPEG_HEADER_OK);
    decoder.out_color_space = gray ? JCS_GRAYSCALE : JCS_EXT_RGBA;
    assert(jpeg_start_decompress(&decoder));
    size_t stride = (size_t)width * (gray ? 1 : 4);
    unsigned char library[width * height * 4];
    while (decoder.output_scanline < decoder.output_height) {
        JSAMPROW row = library + decoder.output_scanline * stride;
        assert(jpeg_read_scanlines(&decoder, &row, 1) == 1);
    }
    assert(jpeg_finish_decompress(&decoder));
    jpeg_destroy_decompress(&decoder);

    NashiSourcePixels ours = {0};
    assert(nashi_source_jpeg(bytes, size, &ours, 1, 0));
    assert(ours.width == width && ours.height == height && ours.stride == stride);
    assert(memcmp(ours.pixels, library, stride * height) == 0);
    nashi_source_free(ours.pixels);
    free(bytes);
}

struct gif_input { size_t offset; };
static int read_gif(GifFileType *file, GifByteType *bytes, int count) {
    struct gif_input *input = file->UserData;
    size_t remaining = sizeof(gif) - input->offset;
    size_t copied = (size_t)count < remaining ? (size_t)count : remaining;
    memcpy(bytes, gif + input->offset, copied);
    input->offset += copied;
    return (int)copied;
}

static void decode_gif(void) {
    struct gif_input input = {0};
    int error = 0;
    GifFileType *file = DGifOpen(&input, read_gif, &error);
    assert(file != NULL);
    assert(DGifSlurp(file) == GIF_OK);
    assert(file->SWidth == 2 && file->SHeight == 2 && file->ImageCount == 1);
    SavedImage *image = &file->SavedImages[0];
    assert(image->ImageDesc.Width == 2 && image->ImageDesc.Height == 2);
    ColorMapObject *map = image->ImageDesc.ColorMap ? image->ImageDesc.ColorMap : file->SColorMap;
    assert(map != NULL);
    for (size_t i = 0; i < 4; ++i) {
        int index = image->RasterBits[i];
        assert(index < map->ColorCount);
        GifColorType c = map->Colors[index];
        unsigned char pixel[] = {c.Red, c.Green, c.Blue};
        check_rgb(pixel, sizeof(pixel), 0);
    }
    assert(DGifCloseFile(file, &error) == GIF_OK);
}

static void decode_webp(void) {
    WebPData data = {webp, sizeof(webp)};
    WebPDemuxer *demux = WebPDemux(&data);
    assert(demux != NULL);
    assert(WebPDemuxGetI(demux, WEBP_FF_CANVAS_WIDTH) == 2);
    assert(WebPDemuxGetI(demux, WEBP_FF_CANVAS_HEIGHT) == 2);
    assert(WebPDemuxGetI(demux, WEBP_FF_FRAME_COUNT) == 1);
    WebPIterator frame;
    assert(WebPDemuxGetFrame(demux, 1, &frame));
    int width = 0, height = 0;
    unsigned char *pixels = WebPDecodeRGB(frame.fragment.bytes, frame.fragment.size, &width, &height);
    assert(pixels != NULL && width == 2 && height == 2);
    check_rgb(pixels, 12, 0);
    WebPFree(pixels);
    WebPDemuxReleaseIterator(&frame);
    WebPDemuxDelete(demux);
}

int main(void) {
    decode_jpeg(jpeg, sizeof(jpeg));
    encode_jpeg();
    decode_gif();
    decode_webp();
    full_size_is_the_librarys(1, 1);
    full_size_is_the_librarys(0, 1);
    full_size_is_the_librarys(0, 2);
    puts("checks: 7");
    return 0;
}
