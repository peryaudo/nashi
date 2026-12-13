// SPDX-License-Identifier: Apache-2.0
// U-I5: a Swift struct as a userInfo value.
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

func probe_Foundation_NSUserActivity_i5_user_info_struct_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    struct Point { var x: Int }
    a.userInfo = ["p": Point(x: 4)]
    r.record("keys", keyList(a.userInfo))
    r.record("x", (a.userInfo?["p"] as? Point)?.x)
}
