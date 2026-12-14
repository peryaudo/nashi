// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_iana_field_names_065(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-11-02")
    let inputs = [
        "Connection",
        "Content-Base",
        "Content-Digest",
        "Content-Disposition",
        "Content-Encoding",
        "Content-ID",
        "Content-Language",
        "Content-Length",
        "Content-Location",
        "Content-MD5",
        "Content-Range",
        "Content-Script-Type",
        "Content-Security-Policy",
        "Content-Security-Policy-Report-Only",
        "Content-Style-Type",
        "Content-Type",
        "Content-Version",
        "Cookie",
        "Cookie2",
        "Cross-Origin-Embedder-Policy",
        "Cross-Origin-Embedder-Policy-Report-Only",
        "Cross-Origin-Opener-Policy",
        "Cross-Origin-Opener-Policy-Report-Only",
        "Cross-Origin-Resource-Policy",
        "CTA-Common-Access-Token",
        "DASL",
        "Date",
        "DAV",
        "Default-Style",
        "Delta-Base",
        "Deprecation",
        "Depth",
        "Derived-From",
        "Destination",
        "Detached-JWS",
        "Differential-ID",
        "Dictionary-ID",
        "Digest",
        "DPoP",
        "DPoP-Nonce",
        "Early-Data",
        "EDIINT-Features",
        "ETag",
        "Expect",
        "Expect-CT",
        "Expires",
        "Ext",
        "Forwarded",
        "From",
        "GetProfile",
        "Hobareg",
        "Host",
        "HTTP2-Settings",
        "If",
        "If-Match",
        "If-Modified-Since",
        "If-None-Match",
        "If-Range",
        "If-Schedule-Tag-Match",
        "If-Unmodified-Since",
        "IM",
        "Include-Referred-Token-Binding-ID",
        "Incremental",
        "Isolation",
        "Keep-Alive",
    ]
    let url = URL(string: "https://example.com/download")!
    let value = "v"
    for name in inputs {
        let lower = name.lowercased()
        let upper = name.uppercased()
        // Use separate responses so case-insensitive duplicate handling cannot affect spelling.
        let lowercaseResponse = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                                headerFields: [lower: value])
        let uppercaseResponse = HTTPURLResponse(url: url, statusCode: 200, httpVersion: "HTTP/1.1",
                                                headerFields: [upper: value])
        r.record(name, [
            "lowercaseKeys": lowercaseResponse?.allHeaderFields.keys.compactMap { $0 as? String }.sorted() ?? [],
            "uppercaseKeys": uppercaseResponse?.allHeaderFields.keys.compactMap { $0 as? String }.sorted() ?? [],
            "lowercaseLookup": uppercaseResponse?.value(forHTTPHeaderField: lower) == value,
            "uppercaseLookup": lowercaseResponse?.value(forHTTPHeaderField: upper) == value,
        ] as [String: Any])
    }
}
