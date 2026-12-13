// SPDX-License-Identifier: Apache-2.0
// U-S1: the class name of an activity.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_s1_class_name(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    r.record("name", String(describing: type(of: a)))
}
