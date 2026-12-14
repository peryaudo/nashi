// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_other_discard_flags(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "id", .value: "two", .domain: "example.com", .path: "/shop"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [("true", [.version: "1", .discard: "TRUE", .maximumAge: "90"]), ("false", [.version: "1", .discard: "FALSE", .maximumAge: "90"]), ("absent", [.version: "1", .maximumAge: "90"])]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.isSessionOnly)
    }
}
