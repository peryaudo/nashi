// SPDX-License-Identifier: Apache-2.0
// userInfo gives back what was put into it.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_userinfo_set_and_read_back(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!
    let e = PropertyListEncoder()
    e.userInfo[key] = "kept"
    r.record("value", e.userInfo[key] as? String)
    r.record("count", e.userInfo.count)
}
