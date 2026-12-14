// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_ports_v0(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("input0", [.version: "0", .port: "80"]),
        ("input1", [.version: "0", .port: "80,443"]),
        ("input2", [.version: "0", .port: "80, 443"]),
        ("input3", [.version: "0", .port: ""]),
        ("input4", [.version: "0", .port: "x"])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.portList?.map(\.intValue))
    }
}
