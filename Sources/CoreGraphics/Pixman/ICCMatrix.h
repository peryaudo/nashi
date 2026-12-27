// SPDX-License-Identifier: Apache-2.0
#ifndef NASHI_ICC_MATRIX_H
#define NASHI_ICC_MATRIX_H

#include <math.h>
#include <stddef.h>
#include <stdint.h>
#include <string.h>

static inline uint32_t nashi_icc_be32(const unsigned char *p) {
    return ((uint32_t)p[0] << 24) | ((uint32_t)p[1] << 16) | ((uint32_t)p[2] << 8) | p[3];
}

static inline unsigned nashi_icc_be16(const unsigned char *p) {
    return ((unsigned)p[0] << 8) | p[1];
}

static inline const unsigned char *nashi_icc_tag(const unsigned char *profile, const char *name,
                                                 size_t *length) {
    uint32_t count = nashi_icc_be32(profile + 128);
    const unsigned char *tag = NULL;
    for (uint32_t i = 0; i < count; ++i) {
        const unsigned char *entry = profile + 132 + (size_t)i * 12;
        if (!memcmp(entry, name, 4)) {
            if (tag) return NULL;
            *length = nashi_icc_be32(entry + 8);
            tag = profile + nashi_icc_be32(entry + 4);
        }
    }
    return tag;
}

static inline double nashi_icc_fixed(const unsigned char *p) {
    return (int32_t)nashi_icc_be32(p) / 65536.0;
}

// Recognize a matrix/TRC encoding with the sRGB curve, not the profile's descriptive name.
// Allow for rounding of the illuminant and fixed-point coefficients.
static inline int nashi_icc_matches(const unsigned char *profile, size_t size, const double matrix[3][3]) {
    if (size < 132 || nashi_icc_be32(profile) != size || memcmp(profile + 36, "acsp", 4) ||
        memcmp(profile + 16, "RGB XYZ ", 8)) return 0;
    uint32_t count = nashi_icc_be32(profile + 128);
    if (count > (size - 132) / 12) return 0;
    for (uint32_t i = 0; i < count; ++i) {
        const unsigned char *entry = profile + 132 + (size_t)i * 12;
        size_t offset = nashi_icc_be32(entry + 4), length = nashi_icc_be32(entry + 8);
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
            unsigned kind = nashi_icc_be16(tag + 8);
            unsigned n = kind == 3 ? 5 : kind == 4 ? 7 : 0;
            if (!n || length < 12 + n*4) return 0;
            for (unsigned k = 0; k < n; ++k)
                if (fabs(nashi_icc_fixed(tag + 12 + k*4) - parameters[k]) > 1.0/65536) return 0;
        } else if (!memcmp(tag, "curv", 4)) {
            uint32_t n = nashi_icc_be32(tag + 8);
            // At least a knot per byte value is needed to distinguish the
            // sampled sRGB curve from a coarse linear approximation.
            if (n < 256 || n > (length - 12)/2) return 0;
            for (uint32_t k = 0; k < n; ++k) {
                double x = (double)k/(n-1);
                double y = x <= 0.04045 ? x/12.92 : pow((x+0.055)/1.055, 2.4);
                if (fabs(nashi_icc_be16(tag + 12 + (size_t)k*2) - y*65535) > 1) return 0;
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

typedef enum {
    NashiICCMatrixUnknown,
    NashiICCMatrixSRGB,
    NashiICCMatrixDisplayP3
} NashiICCMatrix;

static inline NashiICCMatrix nashi_icc_matrix(const unsigned char *profile, size_t size) {
    if (nashi_icc_srgb(profile, size)) return NashiICCMatrixSRGB;
    if (nashi_icc_display_p3(profile, size)) return NashiICCMatrixDisplayP3;
    return NashiICCMatrixUnknown;
}

#endif
