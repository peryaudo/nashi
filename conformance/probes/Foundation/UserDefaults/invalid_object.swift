// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_invalid_object(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.invalid_object")!
    let key = "nashi.defaults.invalid_object.value"
    defer { d.removeObject(forKey: key) }
    d.set(NSObject() as Any, forKey: key)
    r.record("stored", d.object(forKey: key) != nil)
}
