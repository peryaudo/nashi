// SPDX-License-Identifier: Apache-2.0
#pragma once
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    int count, primary, width, height, depth, alpha, premultiplied, primaries, transfer;
    uint32_t item_id;
    int packed_rgb10;
    void *icc, *pixels;
    size_t icc_size, stride;
} NashiHEICImage;

// libheif is an optional, dynamically linked system library (ADR-0389).
#ifdef NASHI_HAVE_LIBHEIF
#include <libheif/heif.h>
static inline int nashi_heif_present(void) { return 1; }

static inline void nashi_heif_metadata(const struct heif_image_handle *handle, NashiHEICImage *out) {
    size_t size = heif_image_handle_get_raw_color_profile_size(handle);
    void *icc = size ? malloc(size) : NULL;
    if (icc && heif_image_handle_get_raw_color_profile(handle, icc).code == heif_error_Ok) {
        out->icc = icc;
        out->icc_size = size;
    } else {
        free(icc);
    }
    struct heif_color_profile_nclx *profile = NULL;
    if (heif_image_handle_get_nclx_color_profile(handle, &profile).code == heif_error_Ok) {
        out->primaries = profile->color_primaries;
        out->transfer = profile->transfer_characteristics;
        heif_nclx_color_profile_free(profile);
    }
}

static inline void nashi_heif_pixels(const struct heif_image_handle *handle, NashiHEICImage *out) {
    int rgb10 = out->depth == 10 && !out->alpha;
    int input_pixel_bytes = rgb10 ? 6 : 4;
    enum heif_chroma chroma = rgb10 ? heif_chroma_interleaved_RRGGBB_BE : heif_chroma_interleaved_RGBA;
    struct heif_image *image = NULL;
    struct heif_error error = heif_decode_image(handle, &image, heif_colorspace_RGB, chroma, NULL);
    if (error.code != heif_error_Ok) return;
    int pitch = 0;
    const uint8_t *plane = heif_image_get_plane_readonly(image, heif_channel_interleaved, &pitch);
    int width = heif_image_get_width(image, heif_channel_interleaved);
    int height = heif_image_get_height(image, heif_channel_interleaved);
    if (plane && width > 0 && height > 0 && pitch > 0 &&
        (size_t)width <= (size_t)pitch / input_pixel_bytes && (size_t)height <= PTRDIFF_MAX / (size_t)pitch) {
        size_t stride = (size_t)width * 4;
        uint8_t *pixels = malloc(stride * (size_t)height);
        if (pixels) {
            for (int row = 0; row < height; row++) {
                const uint8_t *source = plane + (size_t)row * pitch;
                uint8_t *target = pixels + (size_t)row * stride;
                if (!rgb10) {
                    memcpy(target, source, stride);
                    continue;
                }
                for (int column = 0; column < width; column++, source += 6, target += 4) {
                    uint32_t red = (uint32_t)source[0] << 8 | source[1];
                    uint32_t green = (uint32_t)source[2] << 8 | source[3];
                    uint32_t blue = (uint32_t)source[4] << 8 | source[5];
                    uint32_t packed = red << 20 | green << 10 | blue;
                    for (int byte = 0; byte < 4; byte++) target[byte] = (uint8_t)(packed >> (8 * byte));
                }
            }
            out->packed_rgb10 = rgb10;
            out->pixels = pixels;
            out->stride = stride;
            out->width = width;
            out->height = height;
        }
    }
    heif_image_release(image);
}

// A negative index asks for the container inventory only.
static inline void nashi_heif_read(const void *bytes, size_t length, int index, int decode, NashiHEICImage *out) {
    struct heif_context *context = heif_context_alloc();
    if (!context) return;
    if (heif_context_read_from_memory_without_copy(context, bytes, length, NULL).code != heif_error_Ok)
        goto done;
    int count = heif_context_get_number_of_top_level_images(context);
    if (count <= 0 || (size_t)count > SIZE_MAX / sizeof(heif_item_id)) goto done;
    heif_item_id *ids = malloc((size_t)count * sizeof(*ids));
    if (!ids) goto done;
    out->count = heif_context_get_list_of_top_level_image_IDs(context, ids, count);
    heif_item_id primary;
    if (heif_context_get_primary_image_ID(context, &primary).code == heif_error_Ok) {
        for (int i = 0; i < out->count; i++)
            if (ids[i] == primary) out->primary = i;
    }
    struct heif_image_handle *handle = NULL;
    if (index >= 0 && index < out->count &&
        heif_context_get_image_handle(context, ids[index], &handle).code == heif_error_Ok) {
        out->item_id = ids[index];
        out->width = heif_image_handle_get_width(handle);
        out->height = heif_image_handle_get_height(handle);
        out->depth = heif_image_handle_get_luma_bits_per_pixel(handle);
        out->alpha = heif_image_handle_has_alpha_channel(handle);
        out->premultiplied = heif_image_handle_is_premultiplied_alpha(handle);
        nashi_heif_metadata(handle, out);
        if (decode) nashi_heif_pixels(handle, out);
        heif_image_handle_release(handle);
    }
    free(ids);
done:
    heif_context_free(context);
}
#else
static inline int nashi_heif_present(void) { return 0; }
static inline void nashi_heif_read(const void *bytes, size_t length, int index, int decode, NashiHEICImage *out) {
    (void)bytes;
    (void)length;
    (void)index;
    (void)decode;
    (void)out;
}
#endif
