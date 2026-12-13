// SPDX-License-Identifier: Apache-2.0
// U-I1: data, date and double values inside userInfo.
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

func probe_Foundation_NSUserActivity_i1_user_info_kinds_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.i")
    a.userInfo = ["blob": Data(), "when": Date(timeIntervalSince1970: -5), "ratio": -0.125, "off": false]
    r.record("keys", keyList(a.userInfo))
    r.record("blob", (a.userInfo?["blob"] as? Data)?.count)
    r.record("when", (a.userInfo?["when"] as? Date)?.timeIntervalSince1970)
    r.record("ratio", a.userInfo?["ratio"] as? Double)
    r.record("off", a.userInfo?["off"] as? Bool)
}
