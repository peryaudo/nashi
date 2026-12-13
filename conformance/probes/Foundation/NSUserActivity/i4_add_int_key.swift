// SPDX-License-Identifier: Apache-2.0
// U-I4: an integer key added with addUserInfoEntries(from:).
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

func probe_Foundation_NSUserActivity_i4_add_int_key(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.addUserInfoEntries(from: [7: "seven", "s": "text"])
    r.record("keys", keyList(a.userInfo))
    r.record("value", a.userInfo?[7] as? String)
}
