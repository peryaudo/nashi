// SPDX-License-Identifier: Apache-2.0
// U-D0, U-K1: userInfo, requiredUserInfoKeys and keywords of a new activity.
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

func probe_Foundation_NSUserActivity_d0_defaults_collections(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    r.record("user_info", keyList(a.userInfo))
    r.record("required_keys", a.requiredUserInfoKeys.map { $0.sorted() })
    r.record("keywords", a.keywords.sorted())
    r.record("keywords_count", a.keywords.count)
}
