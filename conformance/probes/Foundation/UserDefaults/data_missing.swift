// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_data_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.data_missing")!
    let key = "nashi.defaults.data_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("value", d.data(forKey: key).map { Array($0) })
}
