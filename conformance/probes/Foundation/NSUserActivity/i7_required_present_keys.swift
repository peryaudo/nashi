// SPDX-License-Identifier: Apache-2.0
// U-I7: required keys that userInfo holds.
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

func probe_Foundation_NSUserActivity_i7_required_present_keys(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["a": 1, "b": 2, "c": 3]
    a.requiredUserInfoKeys = ["c", "a"]
    r.record("required", a.requiredUserInfoKeys.map { $0.sorted() })
    r.record("keys", keyList(a.userInfo))
}
