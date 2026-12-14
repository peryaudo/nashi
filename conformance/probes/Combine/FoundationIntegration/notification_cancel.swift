// SPDX-License-Identifier: Apache-2.0
// Spec memo N8.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_cancel(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("event")
    var count = 0
    let token = center.publisher(for: name).sink { _ in count += 1 }
    center.post(name: name, object: nil)
    token.cancel()
    token.cancel()
    center.post(name: name, object: nil)
    r.record("count", count)
}
