// SPDX-License-Identifier: Apache-2.0
// U-I5: userInfo while a dictionary holding a plain object exists and is not assigned.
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

func probe_Foundation_NSUserActivity_i5_invalid_value_unassigned(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["k": "v"]
    let invalid: [AnyHashable: Any] = ["o": NSObject()]
    r.record("invalidCount", invalid.count)
    r.record("keys", keyList(a.userInfo))
}
