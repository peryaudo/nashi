// SPDX-License-Identifier: Apache-2.0
// userInfo returns what was stored.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_userinfo_set_and_read_back(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!

    let e = JSONEncoder()
    e.userInfo[key] = "abc"
    r.record("count", e.userInfo.count)
    r.record("value", e.userInfo[key] as? String)
}
