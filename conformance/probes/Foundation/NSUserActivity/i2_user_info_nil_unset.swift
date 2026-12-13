// SPDX-License-Identifier: Apache-2.0
// U-I2: userInfo set to nil when never set.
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

func probe_Foundation_NSUserActivity_i2_user_info_nil_unset(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = nil
    r.record("keys", keyList(a.userInfo))
}
