// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_UserDefaults_dictionary_conversion_variant(_ r: Recorder) {
    let d = UserDefaults(suiteName: "nashi.defaults.dictionary_conversion_variant")!
    let key = "nashi.defaults.dictionary_conversion_variant.value"
    defer { d.removeObject(forKey: key) }
    let inputs: [Any] = [["other": [8]], false]
    for (index, input) in inputs.enumerated() {
        d.set(input, forKey: key)
        recordDefaultsCollection(String(index), d.dictionary(forKey: key), in: r)
    }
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
