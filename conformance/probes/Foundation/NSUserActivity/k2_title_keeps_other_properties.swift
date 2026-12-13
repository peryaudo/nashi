// SPDX-License-Identifier: Apache-2.0
// U-K2: setting title leaves the type and the other strings.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_k2_title_keeps_other_properties(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.title = "Line 1\nLine 2 é"
    r.record("title", a.title)
    r.record("type", a.activityType)
    r.record("persistent_identifier", a.persistentIdentifier)
}
