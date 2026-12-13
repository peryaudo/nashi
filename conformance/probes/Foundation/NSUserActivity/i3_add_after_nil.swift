// SPDX-License-Identifier: Apache-2.0
// U-I3: entries added after userInfo was set to nil.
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

func probe_Foundation_NSUserActivity_i3_add_after_nil(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["z": 1]
    a.userInfo = nil
    a.addUserInfoEntries(from: ["a": 5])
    r.record("keys", keyList(a.userInfo))
    r.record("a", a.userInfo?["a"] as? Int)
    r.record("b", a.userInfo?["b"] as? Int)
}
