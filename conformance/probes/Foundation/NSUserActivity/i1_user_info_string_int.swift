// SPDX-License-Identifier: Apache-2.0
// U-I1: userInfo with a string and an integer.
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

func probe_Foundation_NSUserActivity_i1_user_info_string_int(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["k": "v", "n": 1]
    let first = a.userInfo
    let second = a.userInfo
    r.record("keys", keyList(first))
    r.record("k_is_string", first?["k"] is String)
    r.record("k", first?["k"] as? String)
    r.record("n", first?["n"] as? Int)
    r.record("n_is_string", first?["n"] is String)
    r.record("reads_equal", NSDictionary(dictionary: first ?? [:]).isEqual(to: second ?? [:]))
}
