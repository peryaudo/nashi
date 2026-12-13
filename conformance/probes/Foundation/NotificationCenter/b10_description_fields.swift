// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NotificationCenter_b10_description_fields(_ r: Recorder) {
    let ns = NSNotification(name: Notification.Name("probeNameZ9"), object: "probeObjectW5" as NSString, userInfo: ["probeKeyQ7": "probeValueV3"])
    let text = ns.description
    r.record("has_name", text.contains("probeNameZ9"))
    r.record("has_object", text.contains("probeObjectW5"))
    r.record("has_key", text.contains("probeKeyQ7"))
    r.record("has_value", text.contains("probeValueV3"))
    r.record("description_equals_debug", ns.description == ns.debugDescription)
}
