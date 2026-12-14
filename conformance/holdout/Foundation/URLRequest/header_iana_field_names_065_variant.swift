// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_iana_field_names_065_variant(_ r: Recorder) {
    // Registry order from docs/spec/Foundation/URLResponse-http-field-names.txt.
    let names = [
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
