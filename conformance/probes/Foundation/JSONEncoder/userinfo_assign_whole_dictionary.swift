// SPDX-License-Identifier: Apache-2.0
// userInfo can be assigned as a whole.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_userinfo_assign_whole_dictionary(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!

    let e = JSONEncoder()
    e.userInfo = [key: 5, CodingUserInfoKey(rawValue: "other")!: "x"]
    r.record("count", e.userInfo.count)
    r.record("value", e.userInfo[key] as? Int)
}
