// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_invalid_array(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.invalid_array")!
    let key = "nashi.defaults.invalid_array.value"
    defer { d.removeObject(forKey: key) }
    d.set([NSObject()] as Any, forKey: key)
    r.record("stored", d.object(forKey: key) != nil)
}
