// SPDX-License-Identifier: Apache-2.0
// Spec memo N2.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_alternate_center(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("other event")
    let sender = NSObject()
    let value = center.publisher(for: name, object: sender)
    r.record("same", value == center.publisher(for: name, object: sender))
    r.record("other center", value == NotificationCenter().publisher(for: name, object: sender))
}
