// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_forced_keys(_ r: Recorder) {
    let d = UserDefaults.standard
    let key = "nashi.defaults.forced-keys"
    let app = Bundle.main.bundleIdentifier
    defer { d.removeObject(forKey: key) }
    r.record("missing", d.objectIsForced(forKey: key))
    r.record("missingInDomain", app.map { d.objectIsForced(forKey: key, inDomain: $0) })
    d.set("value", forKey: key)
    r.record("written", d.objectIsForced(forKey: key))
    r.record("writtenInDomain", app.map { d.objectIsForced(forKey: key, inDomain: $0) })
}
