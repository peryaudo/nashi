// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_nil_suite_sharing(_ r: Recorder) {
    let standard = UserDefaults.standard
    let other = UserDefaults(suiteName: nil)!
    let key = "nashi.defaults.nil_suite_sharing"
    defer { standard.removeObject(forKey: key); other.removeObject(forKey: key) }
    r.record("sameObject", standard === other)
    other.set("other", forKey: key)
    r.record("standardRead", standard.string(forKey: key))
    standard.set("standard", forKey: key)
    r.record("otherRead", other.string(forKey: key))
}
