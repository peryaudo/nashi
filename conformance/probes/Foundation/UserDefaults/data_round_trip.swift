// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_data_round_trip(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.data_round_trip")!
    let key = "nashi.defaults.data_round_trip.value"
    defer { d.removeObject(forKey: key) }
    d.set(Data([0, 127, 255]), forKey: key)
    r.record("value", d.data(forKey: key).map { Array($0) })
}
