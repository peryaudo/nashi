// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_HTTPCookie_c_discard(_ r: Recorder) {
    let required: [HTTPCookiePropertyKey: Any] = [.name: "a", .value: "1", .path: "/", .domain: "example.com"]
    let cases: [(String, [HTTPCookiePropertyKey: Any?])] = [
        ("v0_d0_agefalse", [.version: "0", .discard: "TRUE", .maximumAge: nil]),
        ("v0_d0_agetrue", [.version: "0", .discard: "TRUE", .maximumAge: "3600"]),
        ("v0_d1_agefalse", [.version: "0", .discard: "FALSE", .maximumAge: nil]),
        ("v0_d1_agetrue", [.version: "0", .discard: "FALSE", .maximumAge: "3600"]),
        ("v0_d2_agefalse", [.version: "0", .discard: "true", .maximumAge: nil]),
        ("v0_d2_agetrue", [.version: "0", .discard: "true", .maximumAge: "3600"]),
        ("v0_d3_agefalse", [.version: "0", .discard: "yes", .maximumAge: nil]),
        ("v0_d3_agetrue", [.version: "0", .discard: "yes", .maximumAge: "3600"]),
        ("v0_d4_agefalse", [.version: "0", .discard: nil, .maximumAge: nil]),
        ("v0_d4_agetrue", [.version: "0", .discard: nil, .maximumAge: "3600"]),
        ("v1_d0_agefalse", [.version: "1", .discard: "TRUE", .maximumAge: nil]),
        ("v1_d0_agetrue", [.version: "1", .discard: "TRUE", .maximumAge: "3600"]),
        ("v1_d1_agefalse", [.version: "1", .discard: "FALSE", .maximumAge: nil]),
        ("v1_d1_agetrue", [.version: "1", .discard: "FALSE", .maximumAge: "3600"]),
        ("v1_d2_agefalse", [.version: "1", .discard: "true", .maximumAge: nil]),
        ("v1_d2_agetrue", [.version: "1", .discard: "true", .maximumAge: "3600"]),
        ("v1_d3_agefalse", [.version: "1", .discard: "yes", .maximumAge: nil]),
        ("v1_d3_agetrue", [.version: "1", .discard: "yes", .maximumAge: "3600"]),
        ("v1_d4_agefalse", [.version: "1", .discard: nil, .maximumAge: nil]),
        ("v1_d4_agetrue", [.version: "1", .discard: nil, .maximumAge: "3600"])
    ]
    for (label, changes) in cases {
        var properties = required
        for (key, value) in changes { properties[key] = value }
        let cookie = HTTPCookie(properties: properties)
        r.record(label, cookie?.isSessionOnly)
    }
}
