// SPDX-License-Identifier: Apache-2.0
// U-C1: activityType read back after init(activityType:) with spaces and a non-ASCII letter.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_c1_type_spaces_non_ascii(_ r: Recorder) {
    let a = NSUserActivity(activityType: "a b é")
    r.record("type", a.activityType)
    r.record("count", a.activityType.utf8.count)
}
