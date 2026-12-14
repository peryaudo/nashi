// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_other_required_keys(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "id", .value: "two", .domain: "example.com", .path: "/shop"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [("missing_name", [.name: nil]), ("missing_value", [.value: nil]), ("full", [:])]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie != nil)
    }
}
