// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URLRequest_header_iana_field_names_130_variant(_ r: Recorder) {
    // Registry order from docs/spec/Foundation/URLResponse-http-field-names.txt.
    let names = [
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
