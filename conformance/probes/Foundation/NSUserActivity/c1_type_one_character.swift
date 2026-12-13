// SPDX-License-Identifier: Apache-2.0
// U-C1: activityType read back after init(activityType:) with a one-character string.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c1_type_one_character(_ r: Recorder) {
    let a = NSUserActivity(activityType: "a")
    r.record("type", a.activityType)
    r.record("count", a.activityType.utf8.count)
}
