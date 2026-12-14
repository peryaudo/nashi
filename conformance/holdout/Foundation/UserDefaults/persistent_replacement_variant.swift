// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_persistent_replacement_variant(_ r: Recorder) {
    let name = "nashi.defaults.persistent-variant"
    let d = UserDefaults(suiteName: name)!
    defer { d.removePersistentDomain(forName: name) }
    recordDefaultsCollection("before", d.persistentDomain(forName: name), in: r)
    d.setPersistentDomain(["first": 15, "old": 0], forName: name)
    recordDefaultsCollection("domain", d.persistentDomain(forName: name), in: r)
    d.setPersistentDomain(["first": 21], forName: name)
    recordDefaultsCollection("replacement", d.persistentDomain(forName: name), in: r)
    r.record("lookup", d.integer(forKey: "first"))
    d.removePersistentDomain(forName: name)
    recordDefaultsCollection("removed", d.persistentDomain(forName: name), in: r)
}

private func recordDefaultsCollection(_ key: String, _ value: Any?, in recorder: Recorder) {
    guard let value else {
        recorder.record(key, nil)
        return
    }
    // Serialize the Foundation collection without passing bridged members to ProbeKit.
    guard JSONSerialization.isValidJSONObject(value),
          let data = try? JSONSerialization.data(withJSONObject: value, options: .sortedKeys) else {
        recorder.record(key, "invalid JSON collection")
        return
    }
    recorder.record(key, String(decoding: data, as: UTF8.self))
}
