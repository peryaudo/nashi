// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_invalid_null(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.invalid_null")!
    let key = "nashi.defaults.invalid_null.value"
    defer { d.removeObject(forKey: key) }
    d.set(NSNull() as Any, forKey: key)
    r.record("stored", d.object(forKey: key) != nil)
}
