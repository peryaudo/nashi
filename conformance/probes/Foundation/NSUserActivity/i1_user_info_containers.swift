// SPDX-License-Identifier: Apache-2.0
// U-I1: userInfo with array, dictionary and set values.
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

func probe_Foundation_NSUserActivity_i1_user_info_containers(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["array": ["x", "y"], "dictionary": ["a": 1], "set": Set(["s", "t"])]
    let info = a.userInfo
    r.record("keys", keyList(info))
    r.record("array", info?["array"] as? [String])
    r.record("dictionary", info?["dictionary"] as? [String: Int])
    r.record("set", (info?["set"] as? Set<String>)?.sorted())
}
