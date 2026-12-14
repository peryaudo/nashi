// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_array_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.array_round_trip")!
    let key = "nashi.defaults.array_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set([1, ["k": "v"]] as [Any], forKey: key)
    let value = d.array(forKey: key)
    r.record("count", value?.count)
    r.record("first", value?.first as? Int)
    let nested = value?.last as? [String: String]
    r.record("nested", nested)
}
