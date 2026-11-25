// SPDX-License-Identifier: Apache-2.0
// Two keys made from the same raw value are one key.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_userinfo_same_raw_value(_ r: Recorder) {
    let e = PropertyListEncoder()
    e.userInfo[CodingUserInfoKey(rawValue: "context")!] = "first"
    e.userInfo[CodingUserInfoKey(rawValue: "context")!] = "second"
    r.record("count", e.userInfo.count)
    r.record("value", e.userInfo[CodingUserInfoKey(rawValue: "context")!] as? String)
}
