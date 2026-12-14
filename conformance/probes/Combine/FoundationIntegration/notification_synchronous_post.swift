// SPDX-License-Identifier: Apache-2.0
// Spec memo N7.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_notification_synchronous_post(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("event")
    var count = 0
    let token = center.publisher(for: name).sink { _ in count += 1 }
    center.post(name: name, object: nil)
    r.record("before post returns", count)
    withExtendedLifetime(token) {}
}
