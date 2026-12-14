// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_maximum_age(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("input0", [.version: "0", .maximumAge: "3600"]),
        ("input1", [.version: "1", .maximumAge: "3600"]),
        ("input2", [.version: "1", .maximumAge: "0"]),
        ("input3", [.version: "1", .maximumAge: "-1"]),
        ("input4", [.version: "1", .maximumAge: "x"])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label + "_created", cookie != nil)
        r.record(label + "_has_expiry", cookie?.expiresDate != nil)
        r.record(label + "_expires_in_hour", cookie?.expiresDate.map {
            abs($0.timeIntervalSinceNow - 3600) < 10
        })
        r.record(label + "_session", cookie?.isSessionOnly)
    }
}
