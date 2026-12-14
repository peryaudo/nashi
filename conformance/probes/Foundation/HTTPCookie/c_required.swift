// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_required(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("complete", [:]), ("no_name", [.name: nil]), ("no_value", [.value: nil]),
        ("no_path", [.path: nil]), ("no_domain", [.domain: nil]),
        ("origin", [.domain: nil, .originURL: URL(string: "https://example.com/a/b")!]),
        ("origin_no_path", [.domain: nil, .path: nil, .originURL: URL(string: "https://example.com/a/b")!]),
        ("both", [.originURL: URL(string: "https://other.example/a/b")!])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label + "_created", cookie != nil)
        r.record(label + "_domain", cookie?.domain)
        r.record(label + "_path", cookie?.path)
    }
}
