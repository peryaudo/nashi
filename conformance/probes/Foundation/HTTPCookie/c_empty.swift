// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_empty(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("name", [.name: ""]), ("value", [.value: ""]), ("path", [.path: ""]), ("domain", [.domain: ""])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label + "_created", cookie != nil)
        r.record(label + "_name", cookie?.name)
        r.record(label + "_value", cookie?.value)
        r.record(label + "_path", cookie?.path)
        r.record(label + "_domain", cookie?.domain)
    }
}
