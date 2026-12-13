// SPDX-License-Identifier: Apache-2.0
// U-K3: targetContentIdentifier set to nil after a value.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_target_content_nil_after_value(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.targetContentIdentifier = "x"
    a.targetContentIdentifier = nil
    r.record("id", a.targetContentIdentifier)
}
