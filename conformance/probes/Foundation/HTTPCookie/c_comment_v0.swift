// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_comment_v0(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("string", [.version: "0", .comment: "c", .commentURL: "https://example.com/c"]),
        ("url", [.version: "0", .comment: "c", .commentURL: URL(string: "https://example.com/c")!])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label + "_created", cookie != nil)
        r.record(label + "_comment", cookie?.comment)
        r.record(label + "_url", cookie?.commentURL?.absoluteString)
    }
}
