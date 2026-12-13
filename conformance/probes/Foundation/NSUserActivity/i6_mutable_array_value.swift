// SPDX-License-Identifier: Apache-2.0
// U-I6: a mutable array changed after userInfo is assigned.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_i6_mutable_array_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    let list = NSMutableArray(array: ["x"])
    a.userInfo = ["list": list]
    list.add("y")
    r.record("value", a.userInfo?["list"] as? [String])
}
