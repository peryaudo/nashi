// SPDX-License-Identifier: Apache-2.0
// A whole dictionary assigned to userInfo replaces what was there.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_userinfo_assign_whole_dictionary(_ r: Recorder) {
    let a = CodingUserInfoKey(rawValue: "a")!
    let b = CodingUserInfoKey(rawValue: "b")!
    let e = PropertyListEncoder()
    e.userInfo[a] = "old"
    e.userInfo = [b: "new"]
    r.record("a", e.userInfo[a] as? String)
    r.record("b", e.userInfo[b] as? String)
    r.record("count", e.userInfo.count)
}
