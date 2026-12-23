// SPDX-License-Identifier: Apache-2.0
#include "shim.h"
#include <curl/curl.h>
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
