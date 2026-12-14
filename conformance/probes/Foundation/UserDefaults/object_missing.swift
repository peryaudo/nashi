// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_object_missing(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.object_missing")!
    let key = "nashi.defaults.object_missing.value"
    defer { d.removeObject(forKey: key) }
    r.record("missing", d.object(forKey: key) == nil)
}
