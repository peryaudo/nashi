// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_other_same_site(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("input0", [.sameSitePolicy: "STRICT"]),
        ("input1", [.sameSitePolicy: "LAX"]),
        ("input2", [.sameSitePolicy: "Strict"]),
        ("input3", [.sameSitePolicy: "None"]),
        ("input4", [.sameSitePolicy: ""])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.sameSitePolicy?.rawValue)
    }
}
