// SPDX-License-Identifier: Apache-2.0
// U-D0: the optional strings of a new activity.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_d0_defaults_strings(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    r.record("title", a.title)
    r.record("persistent_identifier", a.persistentIdentifier)
    r.record("target_content_identifier", a.targetContentIdentifier)
}
