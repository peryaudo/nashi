// SPDX-License-Identifier: Apache-2.0
// U-S1: whether the description holds the title and a userInfo value.
import Foundation
import ProbeKit

func probe_Foundation_NSUserActivity_s1_description_contains_title(_ r: Recorder) {
    let a = NSUserActivity(activityType: "com.example.view")
    a.title = "TitleMarker"
    a.userInfo = ["KeyMarker": "ValueMarker"]
    r.record("title", a.description.contains("TitleMarker"))
    r.record("key", a.description.contains("KeyMarker"))
    r.record("value", a.description.contains("ValueMarker"))
}
