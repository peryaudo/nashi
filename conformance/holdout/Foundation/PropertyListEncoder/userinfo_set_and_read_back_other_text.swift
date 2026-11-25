// SPDX-License-Identifier: Apache-2.0
// userInfo returns the entry that was stored, with another key and value.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_userinfo_set_and_read_back_other_text(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "scope")!
    let e = PropertyListEncoder()
    e.userInfo[key] = "held"
    r.record("value", e.userInfo[key] as? String)
    r.record("count", e.userInfo.count)
}
