// SPDX-License-Identifier: Apache-2.0
// userInfo holds a value that is not a string.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_userinfo_int_value(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "number")!
    let e = PropertyListEncoder()
    e.userInfo[key] = 12
    r.record("value", e.userInfo[key] as? Int)
    r.record("asString", e.userInfo[key] as? String)
}
