// SPDX-License-Identifier: Apache-2.0
// An encoder is a reference: user info set through a second name shows through the first.
import Foundation
import ProbeKit

func probe_Foundation_PropertyListEncoder_init_reference_semantics_user_info(_ r: Recorder) {
    let key = CodingUserInfoKey(rawValue: "context")!
    let a = PropertyListEncoder()
    let b = a
    b.userInfo[key] = "shared"
    r.record("first", a.userInfo[key] as? String)
    r.record("count", a.userInfo.count)
}
