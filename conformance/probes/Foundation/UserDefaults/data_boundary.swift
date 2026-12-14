// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_data_boundary(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.data_boundary")!
    let key = "nashi.defaults.data_boundary.value"
    defer { d.removeObject(forKey: key) }
    d.set(Data(), forKey: key)
    r.record("value", d.data(forKey: key).map { Array($0) })
}
