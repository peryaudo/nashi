// SPDX-License-Identifier: Apache-2.0
// U-I3: entries added twice with a common key.
import Foundation
import ProbeKit

private func keyList(_ d: [AnyHashable: Any]?) -> [String]? {
    d.map { dictionary in
        dictionary.keys.map { key -> String in
            if let s = key.base as? String { return "string:" + s }
            if let i = key.base as? Int { return "int:\(i)" }
            return "other"
        }.sorted()
    }
}

func probe_Foundation_NSUserActivity_i3_add_merge(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.addUserInfoEntries(from: ["a": 1])
    a.addUserInfoEntries(from: ["a": 2, "b": 3])
    r.record("keys", keyList(a.userInfo))
    r.record("a", a.userInfo?["a"] as? Int)
    r.record("b", a.userInfo?["b"] as? Int)
}
