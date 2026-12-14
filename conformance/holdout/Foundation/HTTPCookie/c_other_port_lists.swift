// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_other_port_lists(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "id", .value: "two", .domain: "example.com", .path: "/shop"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [("pair", [.version: "1", .port: "8080,8443"]), ("space", [.version: "1", .port: "8080, 8443"]), ("empty", [.version: "1", .port: ""])]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.portList?.map(\.intValue))
    }
}
