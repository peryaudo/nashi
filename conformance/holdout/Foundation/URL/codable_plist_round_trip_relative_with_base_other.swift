// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_plist_round_trip_relative_with_base_other(_ r: Recorder) {
    guard let base = URL(string: "https://example.org/x/y/z") else {
        r.record("base", false)
        return
    }
    guard let u = URL(string: "../e?k", relativeTo: base) else {
        r.record("parsed", false)
        return
    }
    guard let data = try? PropertyListEncoder().encode([u]), let back = try? PropertyListDecoder().decode([URL].self, from: data), let v = back.first else {
        r.record("roundTrip", false)
        return
    }
    r.record("equal", v == u)
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
}
