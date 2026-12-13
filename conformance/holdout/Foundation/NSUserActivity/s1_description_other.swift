// SPDX-License-Identifier: Apache-2.0
// U-S1: the class name and whether the description holds the type.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_s1_description_other(_ r: Recorder) {
    let a = NSUserActivity(activityType: "org.sample.s")
    r.record("name", String(describing: type(of: a)))
    r.record("description", a.description.contains("org.sample.s"))
}
