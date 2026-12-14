// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_suite_init_variant(_ r: Recorder) {
    let name = "nashi.defaults.suite-init-variant"
    let key = name + ".key"
    let first = UserDefaults(suiteName: name)
    let second = UserDefaults(suiteName: name)
    r.record("firstExists", first != nil)
    r.record("secondExists", second != nil)
    guard let first else { return }
    defer { first.removeObject(forKey: key) }
    first.set("alternate", forKey: key)
    r.record("standard", UserDefaults.standard.string(forKey: key))
    r.record("second", second?.string(forKey: key))
}
