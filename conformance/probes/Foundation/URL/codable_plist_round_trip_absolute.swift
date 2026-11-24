// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_plist_round_trip_absolute(_ r: Recorder) {
    guard let u = URL(string: "http://example.com/a/b?q=1#f") else {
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
