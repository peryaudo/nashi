// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_expiry_readback(_ r: Recorder) {
    let future = Date(timeIntervalSince1970: 2_139_722_880)
    let past = Date(timeIntervalSince1970: 1)
    let cases: [(String, Any?, Date?)] = [
        ("future", future, future),
        ("past", past, past),
        ("year_2030", Date(timeIntervalSince1970: 1_893_456_000), Date(timeIntervalSince1970: 1_893_456_000)),
        ("year_2100", Date(timeIntervalSince1970: 4_102_444_800), Date(timeIntervalSince1970: 4_102_444_800)),
        ("text", "Wed, 21 Oct 2037 07:28:00 GMT", future),
        ("invalid", "invalid", nil),
        ("missing", nil, nil)
    ]
    let now = Date()
    var absoluteReadbacks: [String: Date] = [:]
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
        if let supplied = expiry as? Date, let readback {
            absoluteReadbacks[label] = readback
            r.record(label + "_shortened", readback < supplied)
            r.record(label + "_near_400_days_from_creation",
                     abs(readback.timeIntervalSince(now) - 400 * 86_400) < 10)
        }
    }
    if let earlier = absoluteReadbacks["future"], let later = absoluteReadbacks["year_2100"] {
        r.record("far_future_dates_share_ceiling", abs(later.timeIntervalSince(earlier)) < 1)
    }
}
