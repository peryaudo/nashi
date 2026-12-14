// SPDX-License-Identifier: Apache-2.0
// Spec memo N11.
import Foundation
import Combine
import ProbeKit

func probe_Combine_FoundationIntegration_notification_description(_ r: Recorder) {
    let center = NotificationCenter()
    let name = Notification.Name("event")
    final class Stream: TextOutputStream {
        var text = ""
        func write(_ string: String) { text += string }
    }
    let stream = Stream()
    let token = center.publisher(for: name).print("x", to: stream).sink { _ in }
    let lines = stream.text.split(separator: "\n").filter { $0.contains("receive subscription:") }
    r.record("subscription", lines.map(String.init))
    withExtendedLifetime(token) {}
}
