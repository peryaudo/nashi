// SPDX-License-Identifier: Apache-2.0
#include "shim.h"
#include <openssl/evp.h>

// OpenSSL before 3 is not under Apache-2.0.
#if OPENSSL_VERSION_MAJOR < 3
#error "CryptoKit needs OpenSSL 3 or later"
#endif

// A nashi_digest is an EVP_MD_CTX.
static EVP_MD_CTX *context(const nashi_digest *digest) {
    return (EVP_MD_CTX *)digest;
}

static const EVP_MD *method(nashi_digest_algorithm algorithm) {
    switch (algorithm) {
    case NASHI_DIGEST_MD5: return EVP_md5();
    case NASHI_DIGEST_SHA1: return EVP_sha1();
    case NASHI_DIGEST_SHA256: return EVP_sha256();
    case NASHI_DIGEST_SHA384: return EVP_sha384();
    case NASHI_DIGEST_SHA512: return EVP_sha512();
    }
    return NULL;
}

nashi_digest *nashi_digest_create(nashi_digest_algorithm algorithm) {
    const EVP_MD *type = method(algorithm);
    if (!type) return NULL;
    EVP_MD_CTX *made = EVP_MD_CTX_new();
    if (made && EVP_DigestInit_ex(made, type, NULL) != 1) {
        EVP_MD_CTX_free(made);
        return NULL;
    }
    return (nashi_digest *)made;
}

nashi_digest *nashi_digest_copy(const nashi_digest *digest) {
    EVP_MD_CTX *made = EVP_MD_CTX_new();
    if (made && EVP_MD_CTX_copy_ex(made, context(digest)) != 1) {
        EVP_MD_CTX_free(made);
        return NULL;
    }
    return (nashi_digest *)made;
}

bool nashi_digest_update(nashi_digest *digest, const void *bytes, size_t count) {
    return EVP_DigestUpdate(context(digest), bytes, count) == 1;
}

size_t nashi_digest_finish(const nashi_digest *digest, unsigned char *out, size_t capacity) {
    int size = EVP_MD_CTX_get_size(context(digest));
    if (size <= 0 || capacity < (size_t)size) return 0;
    nashi_digest *last = nashi_digest_copy(digest);
    if (!last) return 0;
    unsigned int written = 0;
    bool finished = EVP_DigestFinal_ex(context(last), out, &written) == 1;
    nashi_digest_destroy(last);
    return finished ? written : 0;
}

void nashi_digest_destroy(nashi_digest *digest) {
    EVP_MD_CTX_free(context(digest));
}
