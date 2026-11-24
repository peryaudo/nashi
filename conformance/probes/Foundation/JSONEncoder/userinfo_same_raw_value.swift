// SPDX-License-Identifier: Apache-2.0
// Two keys made from the same raw value address one entry.
import Foundation
import ProbeKit

func probe_Foundation_JSONEncoder_userinfo_same_raw_value(_ r: Recorder) {
    let e = JSONEncoder()
    e.userInfo[CodingUserInfoKey(rawValue: "k")!] = "first"
    e.userInfo[CodingUserInfoKey(rawValue: "k")!] = "second"
    r.record("count", e.userInfo.count)
    r.record("value", e.userInfo[CodingUserInfoKey(rawValue: "k")!] as? String)
}
