// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLResponse_http_iana_field_names_000(_ r: Recorder) {
    // IANA input list in docs/spec/Foundation, fetched 2026-12-14.
    r.record("registryLastUpdated", "2026-11-02")
    let inputs = [
        "A-IM",
        "Accept",
        "Accept-Additions",
        "Accept-CH",
        "Accept-Charset",
        "Accept-Datetime",
        "Accept-Encoding",
        "Accept-Features",
        "Accept-Language",
        "Accept-Patch",
        "Accept-Post",
        "Accept-Query",
        "Accept-Ranges",
        "Accept-Signature",
        "Access-Control",
        "Access-Control-Allow-Credentials",
        "Access-Control-Allow-Headers",
        "Access-Control-Allow-Methods",
        "Access-Control-Allow-Origin",
        "Access-Control-Expose-Headers",
        "Access-Control-Max-Age",
        "Access-Control-Request-Headers",
        "Access-Control-Request-Method",
        "Activate-Storage-Access",
        "Age",
        "Allow",
        "ALPN",
        "Alt-Svc",
        "Alt-Used",
        "Alternates",
        "AMP-Cache-Transform",
        "Apply-To-Redirect-Ref",
        "Authentication-Control",
        "Authentication-Info",
        "Authorization",
        "Available-Dictionary",
        "C-Ext",
        "C-Man",
        "C-Opt",
        "C-PEP",
        "C-PEP-Info",
        "Cache-Control",
        "Cache-Group-Invalidation",
        "Cache-Groups",
        "Cache-Status",
        "Cal-Managed-ID",
        "CalDAV-Timezones",
        "Capsule-Protocol",
        "CDN-Cache-Control",
        "CDN-Loop",
        "Cert-Not-After",
        "Cert-Not-Before",
        "Clear-Site-Data",
        "Client-Cert",
        "Client-Cert-Chain",
        "Close",
        "CMCD-Object",
        "CMCD-Request",
        "CMCD-Session",
        "CMCD-Status",
        "CMSD-Dynamic",
        "CMSD-Static",
        "Concealed-Auth-Export",
        "Configuration-Context",
        "Connect-UDP-Bind",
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
