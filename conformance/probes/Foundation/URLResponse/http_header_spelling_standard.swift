// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_header_spelling_standard(_ r: Recorder) {
    let url = URL(string: "https://example.com/a")!
    let names = [
        "accept-charset", "accept-encoding", "accept-language", "accept-patch", "accept-post",
        "accept-ranges", "access-control-allow-credentials", "access-control-allow-headers",
        "access-control-allow-methods", "access-control-allow-origin", "access-control-expose-headers",
        "access-control-max-age", "access-control-request-headers", "access-control-request-method",
        "alt-svc", "authorization", "cache-control", "clear-site-data", "content-digest",
        "content-location", "content-md5", "content-range", "content-security-policy",
        "content-security-policy-report-only", "cookie", "cross-origin-embedder-policy",
        "cross-origin-opener-policy", "cross-origin-resource-policy", "digest", "etag", "expect",
        "forwarded", "from", "if-match", "if-modified-since", "if-none-match", "if-range",
        "if-unmodified-since", "keep-alive", "last-modified", "link", "max-forwards", "origin",
        "permissions-policy", "priority", "proxy-authenticate", "proxy-authorization", "range",
        "referer", "referrer-policy", "refresh", "retry-after", "sec-fetch-dest", "sec-fetch-mode",
        "sec-fetch-site", "sec-fetch-user", "sec-websocket-accept", "sec-websocket-extensions",
        "sec-websocket-key", "sec-websocket-protocol", "sec-websocket-version", "set-cookie",
        "strict-transport-security", "te", "timing-allow-origin", "trailer", "upgrade", "via",
        "warning", "www-authenticate", "x-content-type-options", "x-frame-options",
    ]
    for name in names {
        for spelling in [name, name.uppercased()] {
            let response = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                           headerFields: [spelling: "probe"])
            r.record(spelling, (response?.allHeaderFields as? [String: String])?.keys.sorted())
        }
    }
    let mixedCaseETag = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                      headerFields: ["eTaG": "probe"])
    r.record("eTaG", (mixedCaseETag?.allHeaderFields as? [String: String])?.keys.sorted())
}
