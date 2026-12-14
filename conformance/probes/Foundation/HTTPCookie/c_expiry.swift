// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_expiry(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("future", [.expires: Date(timeIntervalSince1970: 2_139_682_080)]),
        ("past", [.expires: Date(timeIntervalSince1970: 1)]),
        ("text", [.expires: "Wed, 21 Oct 2037 07:28:00 GMT"]),
        ("invalid", [.expires: "invalid"]),
        ("missing", [.expires: nil])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label + "_created", cookie != nil)
        r.record(label + "_expiry", cookie?.expiresDate?.timeIntervalSince1970)
        r.record(label + "_session", cookie?.isSessionOnly)
    }
}
