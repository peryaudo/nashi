// SPDX-License-Identifier: Apache-2.0
// U-L2: entries added after invalidate().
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

func probe_Foundation_NSUserActivity_l2_add_entries_after_invalidate(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["a": 1]
    a.invalidate()
    a.addUserInfoEntries(from: ["b": 2])
    r.record("keys", keyList(a.userInfo))
}
