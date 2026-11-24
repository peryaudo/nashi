// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_URL_codable_json_round_trip_file(_ r: Recorder) {
    guard let u = URL(string: "file:///nashi/dir/") else {
        r.record("parsed", false)
        return
    }
    guard let data = try? JSONEncoder().encode([u]), let back = try? JSONDecoder().decode([URL].self, from: data), let v = back.first else {
        r.record("roundTrip", false)
        return
    }
    r.record("equal", v == u)
    r.record("relativeString", v.relativeString)
    r.record("baseURL", v.baseURL?.absoluteString)
}
