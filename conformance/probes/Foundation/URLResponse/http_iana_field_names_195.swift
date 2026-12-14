// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_iana_field_names_195(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-11-02")
    let inputs = [
        "Repeatability-Result",
        "Replay-Nonce",
        "Reporting-Endpoints",
        "Repr-Digest",
        "Retry-After",
        "Safe",
        "Schedule-Reply",
        "Schedule-Tag",
        "Sec-Fetch-Dest",
        "Sec-Fetch-Mode",
        "Sec-Fetch-Site",
        "Sec-Fetch-Storage-Access",
        "Sec-Fetch-User",
        "Sec-GPC",
        "Sec-Purpose",
        "Sec-Token-Binding",
        "Sec-WebSocket-Accept",
        "Sec-WebSocket-Extensions",
        "Sec-WebSocket-Key",
        "Sec-WebSocket-Protocol",
        "Sec-WebSocket-Version",
        "Security-Scheme",
        "Server",
        "Server-Timing",
        "Set-Cookie",
        "Set-Cookie2",
        "Set-Txn",
        "SetProfile",
        "Signature",
        "Signature-Input",
        "SLUG",
        "SoapAction",
        "Status-URI",
        "Strict-Transport-Security",
        "Sunset",
        "Surrogate-Capability",
        "Surrogate-Control",
        "TCN",
        "TE",
        "Timeout",
        "Timing-Allow-Origin",
        "Topic",
        "Traceparent",
        "Tracestate",
        "Trailer",
        "Transfer-Encoding",
        "TTL",
        "Unencoded-Digest",
        "Upgrade",
        "Urgency",
        "URI",
        "Use-As-Dictionary",
        "User-Agent",
        "Variant-Vary",
        "Vary",
        "Via",
        "Want-Content-Digest",
        "Want-Digest",
        "Want-Repr-Digest",
        "Want-Unencoded-Digest",
        "Warning",
        "WWW-Authenticate",
        "X-Content-Type-Options",
        "X-Frame-Options",
        "*",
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
