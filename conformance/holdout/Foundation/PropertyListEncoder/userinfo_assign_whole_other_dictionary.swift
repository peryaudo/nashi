// SPDX-License-Identifier: Apache-2.0
// Assigning a whole dictionary to userInfo replaces the earlier entries, with other keys.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_userinfo_assign_whole_other_dictionary(_ r: Recorder) {
    let a = CodingUserInfoKey(rawValue: "first")!
    let b = CodingUserInfoKey(rawValue: "second")!
    let e = PropertyListEncoder()
    e.userInfo[a] = "before"
    e.userInfo = [b: "after"]
    r.record("a", e.userInfo[a] as? String)
    r.record("b", e.userInfo[b] as? String)
    r.record("count", e.userInfo.count)
}
