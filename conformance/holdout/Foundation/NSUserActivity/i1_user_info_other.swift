// SPDX-License-Identifier: Apache-2.0
// U-I1: userInfo with nested containers.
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

func probe_Foundation_NSUserActivity_i1_user_info_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.i")
    a.userInfo = ["outer": ["inner": [1, 2]], "count": 40]
    r.record("keys", keyList(a.userInfo))
    r.record("inner", (a.userInfo?["outer"] as? [String: [Int]])?["inner"])
    r.record("count", a.userInfo?["count"] as? Int)
}
