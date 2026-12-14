// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_iana_field_names_000_variant(_ r: Recorder) {
    // Registry order from docs/spec/Foundation/URLResponse-http-field-names.txt.
    let names = [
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
    let url = URL(string: "https://example.org/resource")!
    let value = "alternate"
    r.record("registryDate", "2026-11-02")
    for name in names {
        let lower = name.lowercased()
        let upper = name.uppercased()
        var observations: [String: [String: Any]] = [:]
        for (label, field, opposite) in [("lower", lower, upper), ("upper", upper, lower)] {
            var structSet = URLRequest(url: url)
            structSet.setValue(value, forHTTPHeaderField: field)
            let mutableSet = NSMutableURLRequest(url: url)
            mutableSet.setValue(value, forHTTPHeaderField: field)
            var structAdd = URLRequest(url: url)
            structAdd.addValue(value, forHTTPHeaderField: field)
            observations[label] = [
                "structSetKeys": structSet.allHTTPHeaderFields?.keys.sorted() ?? [],
                "mutableSetKeys": mutableSet.allHTTPHeaderFields?.keys.sorted() ?? [],
                "structAddKeys": structAdd.allHTTPHeaderFields?.keys.sorted() ?? [],
                "structSetOppositeLookup": structSet.value(forHTTPHeaderField: opposite) == value,
                "mutableSetOppositeLookup": mutableSet.value(forHTTPHeaderField: opposite) == value,
                "structAddOppositeLookup": structAdd.value(forHTTPHeaderField: opposite) == value,
            ]
        }
        r.record(name, observations)
    }
}
