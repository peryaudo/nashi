// SPDX-License-Identifier: Apache-2.0
// U-I3: entries added over an assigned dictionary.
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

func probe_Foundation_NSUserActivity_i3_add_after_assign(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["a": 10, "c": 30]
    a.addUserInfoEntries(from: ["a": 11, "b": 20])
    r.record("keys", keyList(a.userInfo))
    r.record("a", a.userInfo?["a"] as? Int)
    r.record("b", a.userInfo?["b"] as? Int)
    r.record("c", a.userInfo?["c"] as? Int)
}
