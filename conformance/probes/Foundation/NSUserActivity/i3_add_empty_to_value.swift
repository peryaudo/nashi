// SPDX-License-Identifier: Apache-2.0
// U-I3: an empty dictionary added over a value.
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

func probe_Foundation_NSUserActivity_i3_add_empty_to_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["a": 1]
    a.addUserInfoEntries(from: [:])
    r.record("keys", keyList(a.userInfo))
    r.record("a", a.userInfo?["a"] as? Int)
    r.record("b", a.userInfo?["b"] as? Int)
}
