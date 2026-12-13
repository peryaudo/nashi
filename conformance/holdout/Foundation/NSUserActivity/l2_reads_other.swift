// SPDX-License-Identifier: Apache-2.0
// U-L2: properties after the current activity is invalidated.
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

func probe_Foundation_NSUserActivity_l2_reads_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.l")
    a.title = "kept?"
    a.userInfo = ["q": 5]
    a.keywords = ["m", "n"]
    a.becomeCurrent()
    a.invalidate()
    r.record("title", a.title)
    r.record("keys", keyList(a.userInfo))
    r.record("keywords", a.keywords.sorted())
    a.keywords = ["o"]
    r.record("keywords_after", a.keywords.sorted())
}
