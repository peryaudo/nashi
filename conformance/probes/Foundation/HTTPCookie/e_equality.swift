// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_e_equality(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    guard let original = HTTPCookie(properties: required) else {
        r.record("created", false)
        return
    }
    let changes: [(String, [HTTPCookiePropertyKey: Any])] = [
        ("identical", [:]), ("value", [.value: "2"]),
        ("expires", [.expires: Date(timeIntervalSince1970: 2_000_000_000)]),
        ("domain_case", [.domain: "Example.COM"]), ("name_case", [.name: "A"])
    ]
    for (label, patch) in changes {
        let properties = required.merging(patch) { _, replacement in replacement }
        guard let other = HTTPCookie(properties: properties) else {
            r.record(label, nil)
            continue
        }
        r.record(label, ["equal": original == other, "is_equal": original.isEqual(other),
                         "equal_hash": original.hash == other.hash])
    }
}
