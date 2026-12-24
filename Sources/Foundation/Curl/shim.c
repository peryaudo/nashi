// SPDX-License-Identifier: Apache-2.0
#include "shim.h"
#include <curl/curl.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>

const char *nashi_curl_tls_library(void) {
    return curl_version_info(CURLVERSION_NOW)->ssl_version;
}

bool nashi_curl_has_protocol(const char *scheme) {
    for (const char *const *protocol = curl_version_info(CURLVERSION_NOW)->protocols; *protocol; protocol++) {
        if (strcmp(*protocol, scheme) == 0) return true;
    }
    return false;
}

static pthread_once_t initialized = PTHREAD_ONCE_INIT;
static CURLcode initialization;

static void initialize(void) {
    initialization = curl_global_init(CURL_GLOBAL_DEFAULT);
}

typedef struct {
    const nashi_curl_request *request;
    int64_t offset;
} transfer_state;

static size_t on_header(char *bytes, size_t size, size_t count, void *context) {
    const nashi_curl_request *request = ((transfer_state *)context)->request;
    request->header(request->context, (const uint8_t *)bytes, size * count);
    return size * count;
}

static size_t on_body(char *bytes, size_t size, size_t count, void *context) {
    const nashi_curl_request *request = ((transfer_state *)context)->request;
    request->received(request->context, (const uint8_t *)bytes, size * count);
    return size * count;
}

static size_t on_read(char *buffer, size_t size, size_t count, void *context) {
    transfer_state *state = context;
    const nashi_curl_request *request = state->request;
    size_t left = (size_t)(request->body_length - state->offset);
    size_t length = size * count < left ? size * count : left;
    if (length == 0) return 0;
    memcpy(buffer, request->body + state->offset, length);
    state->offset += (int64_t)length;
    request->sent(request->context, state->offset);
    return length;
}

static int on_seek(void *context, curl_off_t offset, int origin) {
    transfer_state *state = context;
    if (origin != SEEK_SET || offset < 0 || offset > state->request->body_length) return CURL_SEEKFUNC_CANTSEEK;
    state->offset = offset;
    return CURL_SEEKFUNC_OK;
}

static int on_progress(void *context, curl_off_t down_total, curl_off_t down, curl_off_t up_total, curl_off_t up) {
    (void)down_total, (void)down, (void)up_total, (void)up;
    const nashi_curl_request *request = ((transfer_state *)context)->request;
    return request->cancelled(request->context) ? 1 : 0;
}

// OpenSSL's verification results (x509_vfy(3)), named here so that its headers are not needed.
enum {
    UNABLE_TO_GET_ISSUER_CERT = 2,
    CERT_NOT_YET_VALID = 9,
    CERT_HAS_EXPIRED = 10,
    SELF_SIGNED_CERT_IN_CHAIN = 19,
    UNABLE_TO_GET_ISSUER_CERT_LOCALLY = 20,
};

static nashi_curl_end verification_end(CURL *handle) {
    long result = 0;
    if (curl_easy_getinfo(handle, CURLINFO_SSL_VERIFYRESULT, &result) != CURLE_OK) return NASHI_CURL_FAILED;
    switch (result) {
    case CERT_HAS_EXPIRED: return NASHI_CURL_CERTIFICATE_EXPIRED;
    case CERT_NOT_YET_VALID: return NASHI_CURL_CERTIFICATE_NOT_YET_VALID;
    // A chain that ends in a root the machine does not know.
    case SELF_SIGNED_CERT_IN_CHAIN:
    case UNABLE_TO_GET_ISSUER_CERT:
    case UNABLE_TO_GET_ISSUER_CERT_LOCALLY: return NASHI_CURL_CERTIFICATE_UNKNOWN_ROOT;
    // A certificate that signs itself, a name that is not the host's, and every other refusal.
    default: return NASHI_CURL_CERTIFICATE_UNTRUSTED;
    }
}

static nashi_curl_end end_of(CURL *handle, CURLcode code) {
    switch (code) {
    case CURLE_OK: return NASHI_CURL_DONE;
    case CURLE_ABORTED_BY_CALLBACK: return NASHI_CURL_CANCELLED;
    case CURLE_URL_MALFORMAT: return NASHI_CURL_BAD_URL;
    case CURLE_COULDNT_RESOLVE_HOST: return NASHI_CURL_UNKNOWN_HOST;
    case CURLE_COULDNT_CONNECT: return NASHI_CURL_CANNOT_CONNECT;
    case CURLE_GOT_NOTHING:
    case CURLE_PARTIAL_FILE:
    case CURLE_RECV_ERROR:
    case CURLE_SEND_ERROR:
    case CURLE_HTTP2_STREAM: return NASHI_CURL_CONNECTION_LOST;
    case CURLE_UNSUPPORTED_PROTOCOL:
    case CURLE_WEIRD_SERVER_REPLY:
    case CURLE_HTTP2: return NASHI_CURL_BAD_RESPONSE;
    case CURLE_BAD_CONTENT_ENCODING: return NASHI_CURL_BAD_CONTENT_ENCODING;
    case CURLE_SSL_CONNECT_ERROR: return NASHI_CURL_TLS_FAILED;
    case CURLE_PEER_FAILED_VERIFICATION: return verification_end(handle);
    case CURLE_SSL_CACERT_BADFILE: return NASHI_CURL_BAD_CERTIFICATE_FILE;
    default: return NASHI_CURL_FAILED;
    }
}

nashi_curl_end nashi_curl_perform(const nashi_curl_request *request, char *message, size_t message_size) {
    char diagnostic[CURL_ERROR_SIZE] = "";
    if (message_size) message[0] = 0;
    if (pthread_once(&initialized, initialize) != 0 || initialization != CURLE_OK) return NASHI_CURL_FAILED;
    CURL *handle = curl_easy_init();
    if (!handle) return NASHI_CURL_FAILED;

    struct curl_slist *headers = NULL;
    CURLcode code = CURLE_OK;
    // A line libcurl would otherwise add on its own to a large body.
    for (size_t index = 0; index <= request->header_count; index++) {
        const char *line = index < request->header_count ? request->headers[index] : "Expect:";
        struct curl_slist *longer = curl_slist_append(headers, line);
        if (!longer) { code = CURLE_OUT_OF_MEMORY; break; }
        headers = longer;
    }

    transfer_state state = { request, 0 };
#define SET(option, value) do { if (code == CURLE_OK) code = curl_easy_setopt(handle, option, value); } while (0)
    SET(CURLOPT_ERRORBUFFER, diagnostic);
    SET(CURLOPT_URL, request->url);
    SET(CURLOPT_PROTOCOLS_STR, "http,https");
    SET(CURLOPT_NOSIGNAL, 1L);
    SET(CURLOPT_HTTPHEADER, headers);
    SET(CURLOPT_SUPPRESS_CONNECT_HEADERS, 1L);
    // Every coding this libcurl can undo is offered and undone.
    SET(CURLOPT_ACCEPT_ENCODING, "");
    SET(CURLOPT_HEADERFUNCTION, on_header);
    SET(CURLOPT_HEADERDATA, &state);
    SET(CURLOPT_WRITEFUNCTION, on_body);
    SET(CURLOPT_WRITEDATA, &state);
    SET(CURLOPT_XFERINFOFUNCTION, on_progress);
    SET(CURLOPT_XFERINFODATA, &state);
    SET(CURLOPT_NOPROGRESS, 0L);
    if (request->certificates) SET(CURLOPT_CAINFO, request->certificates);
    if (strcmp(request->method, "HEAD") == 0) {
        SET(CURLOPT_NOBODY, 1L);
    } else if (request->body) {
        SET(CURLOPT_UPLOAD, 1L);
        SET(CURLOPT_INFILESIZE_LARGE, (curl_off_t)request->body_length);
        SET(CURLOPT_READFUNCTION, on_read);
        SET(CURLOPT_READDATA, &state);
        SET(CURLOPT_SEEKFUNCTION, on_seek);
        SET(CURLOPT_SEEKDATA, &state);
    }
    SET(CURLOPT_CUSTOMREQUEST, request->method);
#undef SET

    nashi_curl_end end;
    if (code == CURLE_OK) {
        code = curl_easy_perform(handle);
        end = end_of(handle, code);
    } else {
        end = NASHI_CURL_FAILED;
    }
    if (message_size && code != CURLE_OK) {
        snprintf(message, message_size, "%s", diagnostic[0] ? diagnostic : curl_easy_strerror(code));
    }
    curl_easy_cleanup(handle);
    curl_slist_free_all(headers);
    return end;
}
