// SPDX-License-Identifier: Apache-2.0
// U-I6: a mutable string appended to after assignment.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_i6_mutable_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.i")
    let s = NSMutableString(string: "ab")
    a.userInfo = ["m": s]
    s.append("cd")
    r.record("value", a.userInfo?["m"] as? String)
}
