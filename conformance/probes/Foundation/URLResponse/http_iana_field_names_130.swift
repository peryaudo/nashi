// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_iana_field_names_130(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-11-02")
    let inputs = [
        "Label",
        "Last-Event-ID",
        "Last-Modified",
        "Link",
        "Link-Template",
        "Location",
        "Lock-Token",
        "Man",
        "Max-Forwards",
        "Memento-Datetime",
        "Meter",
        "Method-Check",
        "Method-Check-Expires",
        "MIME-Version",
        "Negotiate",
        "NEL",
        "No-Vary-Search",
        "OData-EntityId",
        "OData-Isolation",
        "OData-MaxVersion",
        "OData-Version",
        "Opt",
        "Optional-WWW-Authenticate",
        "Ordering-Type",
        "Origin",
        "Origin-Agent-Cluster",
        "OSCORE",
        "OSLC-Core-Version",
        "Overwrite",
        "P3P",
        "PEP",
        "PEP-Info",
        "Permissions-Policy",
        "PICS-Label",
        "Ping-From",
        "Ping-To",
        "Position",
        "Pragma",
        "Prefer",
        "Preference-Applied",
        "Priority",
        "ProfileObject",
        "Protocol",
        "Protocol-Info",
        "Protocol-Query",
        "Protocol-Request",
        "Proxy-Authenticate",
        "Proxy-Authentication-Info",
        "Proxy-Authorization",
        "Proxy-Features",
        "Proxy-Instruction",
        "Proxy-Public-Address",
        "Proxy-Status",
        "Public",
        "Public-Key-Pins",
        "Public-Key-Pins-Report-Only",
        "Range",
        "Redirect-Ref",
        "Referer",
        "Referer-Root",
        "Referrer-Policy",
        "Refresh",
        "Repeatability-Client-ID",
        "Repeatability-First-Sent",
        "Repeatability-Request-ID",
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
