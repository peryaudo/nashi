// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Progress_user_info_snapshot(_ r: Recorder) {
    let key = ProgressUserInfoKey("custom")
    let p = Progress(parent: nil, userInfo: [key: "first"])
    let before = p.userInfo
    let value = NSMutableString(string: "a")
    p.setUserInfoObject(value, forKey: key)
    value.append("b")
    r.record("old", before[key] as? String)
    r.record("current", p.userInfo[key] as? String)
    p.setUserInfoObject(nil, forKey: key)
    r.record("removed", p.userInfo[key] == nil)
}
