// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_iana_field_names_variant_1(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-11-02")
    let inputs = [
        "Label",
        "Man",
        "Negotiate",
        "Opt",
        "Overwrite",
        "Ping-To",
        "Protocol",
        "Proxy-Features",
        "Range",
        "Repeatability-First-Sent",
        "Safe",
        "Sec-Fetch-User",
        "Sec-WebSocket-Protocol",
        "Set-Txn",
        "Strict-Transport-Security",
        "Timing-Allow-Origin",
        "Unencoded-Digest",
        "Vary",
        "WWW-Authenticate",
    ]
    let url = URL(string: "https://example.org/transfer")!
    let value = "alternate"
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
