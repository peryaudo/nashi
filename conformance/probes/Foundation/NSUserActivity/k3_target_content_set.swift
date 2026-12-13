// SPDX-License-Identifier: Apache-2.0
// U-K3: targetContentIdentifier read back.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_target_content_set(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.targetContentIdentifier = "scene/detail/7"
    r.record("id", a.targetContentIdentifier)
}
