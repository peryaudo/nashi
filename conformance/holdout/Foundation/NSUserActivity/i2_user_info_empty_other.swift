// SPDX-License-Identifier: Apache-2.0
// U-I2: userInfo cleared and set empty.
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

func probe_Foundation_NSUserActivity_i2_user_info_empty_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.i")
    a.userInfo = ["x": "y"]
    a.userInfo = nil
    a.userInfo = [:]
    r.record("keys", keyList(a.userInfo))
}
