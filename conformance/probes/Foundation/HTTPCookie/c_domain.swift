// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_domain(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("input0", [.domain: "Example.COM"]),
        ("input1", [.domain: ".example.com"]),
        ("input2", [.domain: "example.com."]),
        ("input3", [.domain: "localhost"]),
        ("input4", [.domain: "192.0.2.1"])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.domain)
    }
}
