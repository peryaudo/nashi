// SPDX-License-Identifier: Apache-2.0
// U-I6: a mutable string changed after userInfo is assigned.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_i6_mutable_string_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let s = NSMutableString(string: "x")
    a.userInfo = ["s": s]
    s.setString("y")
    r.record("value", a.userInfo?["s"] as? String)
}
