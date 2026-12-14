// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_suite_init_named(_ r: Recorder) {
    let name = "nashi.defaults.named-suite"
    let first = UserDefaults(suiteName: name)
    let second = UserDefaults(suiteName: name)
    r.record("firstExists", first != nil)
    r.record("secondExists", second != nil)
    guard let first else { return }
    let key = "nashi.defaults.suite-init-named"
    defer { first.removeObject(forKey: key) }
    first.set("value", forKey: key)
    r.record("standard", UserDefaults.standard.string(forKey: key))
    r.record("second", second?.string(forKey: key))
}
