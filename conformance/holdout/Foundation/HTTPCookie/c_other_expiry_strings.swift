// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_other_expiry_strings(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "id", .value: "two", .domain: "example.com", .path: "/shop"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [("date", [.expires: "Fri, 01 Jan 2038 00:00:00 GMT"]), ("invalid", [.expires: "tomorrow"]), ("absent", [:])]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.expiresDate?.timeIntervalSince1970)
    }
}
