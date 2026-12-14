// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_characters_value(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("input0", [.value: "x;y"]),
        ("input1", [.value: "x=y"]),
        ("input2", [.value: "x y"]),
        ("input3", [.value: "x\ny"]),
        ("input4", [.value: "café"])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.value)
    }
}
