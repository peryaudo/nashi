// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

private struct InvalidDefaultsValue {}

func probe_Foundation_UserDefaults_invalid_struct(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.invalid_struct")!
    let key = "nashi.defaults.invalid_struct.value"
    defer { d.removeObject(forKey: key) }
    d.set(InvalidDefaultsValue() as Any, forKey: key)
    r.record("stored", d.object(forKey: key) != nil)
}
