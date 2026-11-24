// SPDX-License-Identifier: Apache-2.0
// An entry can be removed.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_userinfo_remove(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!

    let e = JSONEncoder()
    e.userInfo[key] = true
    e.userInfo[key] = nil
    r.record("count", e.userInfo.count)
}
