// SPDX-License-Identifier: Apache-2.0
// Spec memo N1.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_fields(_ r: Recorder) {
    let center = NotificationCenter.default
    let name = Notification.Name("event")
    let sender = NSObject()
    let value = center.publisher(for: name, object: sender)
    r.record("center", value.center === center)
    r.record("name", value.name == name)
    r.record("sender", value.object === sender)
    r.record("default sender omitted", center.publisher(for: name).object == nil)
}
