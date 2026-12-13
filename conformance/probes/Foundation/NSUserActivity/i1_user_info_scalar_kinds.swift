// SPDX-License-Identifier: Apache-2.0
// U-I1: userInfo with data, date, double, Boolean, URL and null values.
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

func probe_Foundation_NSUserActivity_i1_user_info_scalar_kinds(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.userInfo = ["data": Data([1, 2, 3]), "date": Date(timeIntervalSince1970: 100), "double": 2.5, "flag": true, "url": URL(string: "https://example.com/u")!, "null": NSNull()]
    let info = a.userInfo
    r.record("keys", keyList(info))
    r.record("data", (info?["data"] as? Data)?.count)
    r.record("date", (info?["date"] as? Date)?.timeIntervalSince1970)
    r.record("double", info?["double"] as? Double)
    r.record("flag", info?["flag"] as? Bool)
    r.record("url", (info?["url"] as? URL)?.absoluteString)
    r.record("null", info?["null"] is NSNull)
}
