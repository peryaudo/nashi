// SPDX-License-Identifier: Apache-2.0
// Spec memo N2.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_equality(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("event")
    let sender = NSObject()
    let other = NSObject()
    let value = center.publisher(for: name, object: sender)
    r.record("same", value == .init(center: center, name: name, object: sender))
    r.record("other name", value == center.publisher(for: .init("other"), object: sender))
    r.record("other sender", value == center.publisher(for: name, object: other))
    r.record("other center", value == NotificationCenter().publisher(for: name, object: sender))
    r.record("both nil", center.publisher(for: name) == .init(center: center, name: name))
}
