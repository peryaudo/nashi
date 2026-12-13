// SPDX-License-Identifier: Apache-2.0
// U-I5: a plain object inside an array value.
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

func probe_Foundation_NSUserActivity_i5_user_info_nested_object(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["list": [NSObject()]]
    r.record("keys", keyList(a.userInfo))
    r.record("count", (a.userInfo?["list"] as? [Any])?.count)
}
