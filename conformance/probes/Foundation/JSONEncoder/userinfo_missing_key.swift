// SPDX-License-Identifier: Apache-2.0
// A key that was never stored reads as nil.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_userinfo_missing_key(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!

    let e = JSONEncoder()
    e.userInfo[CodingUserInfoKey(rawValue: "other")!] = 1
    r.record("isNil", e.userInfo[key] == nil)
}
