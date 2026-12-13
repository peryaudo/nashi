// SPDX-License-Identifier: Apache-2.0
// U-I3: three additions over one another.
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

func probe_Foundation_NSUserActivity_i3_add_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.i")
    a.addUserInfoEntries(from: ["x": "1"])
    a.addUserInfoEntries(from: ["y": "2"])
    a.addUserInfoEntries(from: ["x": "3"])
    r.record("keys", keyList(a.userInfo))
    r.record("x", a.userInfo?["x"] as? String)
    r.record("y", a.userInfo?["y"] as? String)
}
