// SPDX-License-Identifier: Apache-2.0
// U-I7: requiredUserInfoKeys set to nil after a value.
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

func probe_Foundation_NSUserActivity_i7_required_nil_after_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.requiredUserInfoKeys = ["a"]
    a.requiredUserInfoKeys = nil
    r.record("required", a.requiredUserInfoKeys.map { $0.sorted() })
    r.record("keys", keyList(a.userInfo))
}
