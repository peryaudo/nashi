// SPDX-License-Identifier: Apache-2.0
// U-I5: NSNull and URL values added with addUserInfoEntries(from:).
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

func probe_Foundation_NSUserActivity_i5_add_null_url_values(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.addUserInfoEntries(from: ["n": NSNull(), "u": URL(string: "https://example.com/a")!])
    r.record("keys", keyList(a.userInfo))
    r.record("null", a.userInfo?["n"] is NSNull)
    r.record("url", (a.userInfo?["u"] as? URL)?.absoluteString)
}
