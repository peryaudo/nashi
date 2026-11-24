// SPDX-License-Identifier: Apache-2.0
// Assigning an empty dictionary removes every entry.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_userinfo_remove_all(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!

    let e = JSONEncoder()
    e.userInfo[key] = 1.5
    e.userInfo = [:]
    r.record("isEmpty", e.userInfo.isEmpty)
}
