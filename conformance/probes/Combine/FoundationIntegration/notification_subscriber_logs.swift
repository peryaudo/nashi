// SPDX-License-Identifier: Apache-2.0
// Spec memo N10.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_subscriber_logs(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("event")
    let publisher = center.publisher(for: name)
    var first = 0
    var second = 0
    let a = publisher.sink { _ in first += 1 }
    let b = publisher.sink { _ in second += 1 }
    center.post(name: name, object: nil)
    r.record("first", first)
    r.record("second", second)
    withExtendedLifetime((a, b)) {}
}
