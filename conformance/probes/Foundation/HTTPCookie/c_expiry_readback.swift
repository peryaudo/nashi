// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_expiry_readback(_ r: Recorder) {
    let future = Date(timeIntervalSince1970: 2_139_722_880)
    let past = Date(timeIntervalSince1970: 1)
    let cases: [(String, Any?, Date?)] = [
        ("future", future, future),
        ("past", past, past),
        ("text", "Wed, 21 Oct 2037 07:28:00 GMT", future),
        ("invalid", "invalid", nil),
        ("missing", nil, nil)
    ]
    for (label, expiry, expected) in cases {
        var properties: [HTTPCookiePropertyKey: Any] = [
            .name: "a", .value: "1", .path: "/", .domain: "example.com"
        ]
        properties[.expires] = expiry
        let cookie = HTTPCookie(properties: properties)
        let readback = cookie?.expiresDate
        r.record(label + "_created", cookie != nil)
        r.record(label + "_has_expiry", readback != nil)
        r.record(label + "_matches_fixed_date", expected.map { readback == $0 })
        r.record(label + "_session", cookie?.isSessionOnly)
    }
}
