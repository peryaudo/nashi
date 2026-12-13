// SPDX-License-Identifier: Apache-2.0
// U-K3: targetContentIdentifier set to an empty string.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k3_target_content_empty(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.targetContentIdentifier = ""
    r.record("id", a.targetContentIdentifier)
}
