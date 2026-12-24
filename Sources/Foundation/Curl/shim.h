// SPDX-License-Identifier: Apache-2.0
// Nashi's C interface to the system's libcurl, for Foundation (ADR-0313).
#pragma once
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// The TLS library the loaded libcurl uses, as "OpenSSL/<version>"; NULL when it has none.
__attribute__((visibility("default"))) const char *nashi_curl_tls_library(void);

// Whether the loaded libcurl speaks the protocol of this scheme, in lower case ("https").
__attribute__((visibility("default"))) bool nashi_curl_has_protocol(const char *scheme);

// One HTTP or HTTPS request. No redirect is followed and no cookie is kept: both are the caller's.
typedef struct {
    const char *url;
    const char *method;
    // Lines "Name: value", or "Name;" for an empty value.
    const char *const *headers;
    size_t header_count;
    // NULL when the request has no body; a body of no bytes is not NULL.
    const uint8_t *body;
    int64_t body_length;
    // A file of certificates to trust instead of the system's bundle, or NULL.
    const char *certificates;
    void *context;
    // Each line of each response head as it was received, the empty one that ends it included.
    void (*header)(void *context, const uint8_t *line, size_t length);
    void (*received)(void *context, const uint8_t *bytes, size_t length);
    // The number of body bytes handed to the connection so far.
    void (*sent)(void *context, int64_t total);
    // Asked about once a second and more often while data moves; true ends the request.
    bool (*cancelled)(void *context);
} nashi_curl_request;

// Why a request ended.
typedef enum {
    NASHI_CURL_DONE,
    NASHI_CURL_CANCELLED,
    NASHI_CURL_BAD_URL,
    NASHI_CURL_UNKNOWN_HOST,
    NASHI_CURL_CANNOT_CONNECT,
    NASHI_CURL_CONNECTION_LOST,
    NASHI_CURL_BAD_RESPONSE,
    NASHI_CURL_BAD_CONTENT_ENCODING,
    NASHI_CURL_TLS_FAILED,
    NASHI_CURL_CERTIFICATE_UNTRUSTED,
    NASHI_CURL_CERTIFICATE_EXPIRED,
    NASHI_CURL_CERTIFICATE_NOT_YET_VALID,
    NASHI_CURL_CERTIFICATE_UNKNOWN_ROOT,
    NASHI_CURL_BAD_CERTIFICATE_FILE,
    NASHI_CURL_FAILED,
} nashi_curl_end;

// Runs the request on the calling thread and returns when it has ended. `message` receives at
// most `message_size` bytes of libcurl's diagnostic, terminated.
__attribute__((visibility("default"))) nashi_curl_end nashi_curl_perform(
    const nashi_curl_request *request, char *message, size_t message_size);

#ifdef __cplusplus
}
#endif
