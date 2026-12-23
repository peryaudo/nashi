// SPDX-License-Identifier: Apache-2.0
// Nashi's C interface to the system's libcurl, for Foundation (ADR-0313).
#pragma once
#include <stdbool.h>

#ifdef __cplusplus
extern "C" {
#endif

// The TLS library the loaded libcurl uses, as "OpenSSL/<version>"; NULL when it has none.
__attribute__((visibility("default"))) const char *nashi_curl_tls_library(void);

// Whether the loaded libcurl speaks the protocol of this scheme, in lower case ("https").
__attribute__((visibility("default"))) bool nashi_curl_has_protocol(const char *scheme);

#ifdef __cplusplus
}
#endif
