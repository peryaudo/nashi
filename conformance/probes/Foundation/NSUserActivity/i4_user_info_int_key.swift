// SPDX-License-Identifier: Apache-2.0
// U-I4: userInfo with an integer key.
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

func probe_Foundation_NSUserActivity_i4_user_info_int_key(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = [1: "one"]
    r.record("keys", keyList(a.userInfo))
    r.record("value", a.userInfo?[1] as? String)
}
