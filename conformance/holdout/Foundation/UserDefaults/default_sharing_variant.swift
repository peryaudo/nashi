// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_default_sharing_variant(_ r: Recorder) {
    let d = UserDefaults()
    let standard = UserDefaults.standard
    let key = "nashi.defaults.default-sharing-variant"
    defer { d.removeObject(forKey: key); standard.removeObject(forKey: key) }
    r.record("sameObject", d === standard)
    standard.set(86, forKey: key)
    r.record("otherRead", d.object(forKey: key) as? Int)
    d.set(-63, forKey: key)
    r.record("standardRead", standard.object(forKey: key) as? Int)
}
