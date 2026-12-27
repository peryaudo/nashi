// SPDX-License-Identifier: Apache-2.0
#pragma once
#include <stdint.h>
#include <stdlib.h>
#include <string.h>

typedef struct {
    int count, primary, width, height, depth, alpha, premultiplied, primaries, transfer;
    void *exif, *icc, *pixels;
    size_t exif_size, icc_size, stride;
} NashiHEICImage;

// libheif is an optional, dynamically linked system library (ADR-0389).
#ifdef NASHI_HAVE_LIBHEIF
#include <libheif/heif.h>
static inline int nashi_heif_present(void) { return 1; }

static inline void nashi_heif_metadata(const struct heif_image_handle *handle, NashiHEICImage *out) {
    heif_item_id exif_id;
    if (heif_image_handle_get_list_of_metadata_block_IDs(handle, "Exif", &exif_id, 1) == 1) {
        size_t size = heif_image_handle_get_metadata_size(handle, exif_id);
        void *exif = size ? malloc(size) : NULL;
        if (exif && heif_image_handle_get_metadata(handle, exif_id, exif).code == heif_error_Ok) {
            out->exif = exif;
            out->exif_size = size;
        } else {
            free(exif);
        }
    }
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
    struct heif_image *image = NULL;
    if (heif_decode_image(handle, &image, heif_colorspace_RGB, heif_chroma_interleaved_RGBA, NULL).code != heif_error_Ok)
        return;
    int pitch = 0;
    const uint8_t *plane = heif_image_get_plane_readonly(image, heif_channel_interleaved, &pitch);
    int width = heif_image_get_width(image, heif_channel_interleaved);
    int height = heif_image_get_height(image, heif_channel_interleaved);
    if (plane && width > 0 && height > 0 && pitch > 0 &&
        (size_t)width <= (size_t)pitch / 4 && (size_t)height <= SIZE_MAX / (size_t)pitch) {
        size_t stride = (size_t)width * 4;
        uint8_t *pixels = malloc(stride * (size_t)height);
        if (pixels) {
            for (int row = 0; row < height; row++)
                memcpy(pixels + (size_t)row * stride, plane + (size_t)row * pitch, stride);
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
