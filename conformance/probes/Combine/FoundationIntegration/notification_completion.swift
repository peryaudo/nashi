// SPDX-License-Identifier: Apache-2.0
// Spec memo N12.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_completion(_ r: Recorder) {
    var center: NotificationCenter? = NotificationCenter()
    var finished = false
    let name = Notification.Name("event")
    let token = center?.publisher(for: name).sink(receiveCompletion: { _ in finished = true }, receiveValue: { _ in })
    center?.post(name: name, object: nil)
    center = nil
    r.record("finished", finished)
    withExtendedLifetime(token) {}
}
