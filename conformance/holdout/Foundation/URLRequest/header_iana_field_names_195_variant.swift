// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_iana_field_names_195_variant(_ r: Recorder) {
    // Registry order from docs/spec/Foundation/URLResponse-http-field-names.txt.
    let names = [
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
