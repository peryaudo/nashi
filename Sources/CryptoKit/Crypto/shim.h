// SPDX-License-Identifier: Apache-2.0
// Nashi's C interface to the system's libcrypto, for CryptoKit (ADR-0313).
#pragma once
#include <stdbool.h>
#include <stddef.h>

#ifdef __cplusplus
extern "C" {
#endif

typedef enum {
    NASHI_DIGEST_MD5,
    NASHI_DIGEST_SHA1,
    NASHI_DIGEST_SHA256,
    NASHI_DIGEST_SHA384,
    NASHI_DIGEST_SHA512,
} nashi_digest_algorithm;

// The state of one message digest.
typedef struct nashi_digest nashi_digest;

// NULL when the algorithm is none of the above or libcrypto does not provide it.
__attribute__((visibility("default"))) nashi_digest *nashi_digest_create(nashi_digest_algorithm algorithm);

// A state of its own with the same input so far; NULL on failure.
__attribute__((visibility("default"))) nashi_digest *nashi_digest_copy(const nashi_digest *digest);

__attribute__((visibility("default"))) bool nashi_digest_update(nashi_digest *digest, const void *bytes, size_t count);

// Writes the digest of the input so far to `out` and returns its length; `digest` takes more input
// afterwards. Returns 0, writing nothing, when `capacity` is too small or libcrypto fails.
__attribute__((visibility("default"))) size_t nashi_digest_finish(const nashi_digest *digest, unsigned char *out, size_t capacity);

// Does nothing for NULL.
__attribute__((visibility("default"))) void nashi_digest_destroy(nashi_digest *digest);

#ifdef __cplusplus
}
#endif
