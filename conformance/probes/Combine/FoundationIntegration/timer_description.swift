// SPDX-License-Identifier: Apache-2.0
// Spec memo T12.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_description(_ r: Recorder) {
    final class Stream: TextOutputStream {
            var text = ""
            func write(_ string: String) { text += string }
        }
        let stream = Stream()
        let token = Timer.publish(every: 0.5, on: .main, in: .default).print("x", to: stream).sink { _ in }
        let lines = stream.text.split(separator: "\n").filter { $0.contains("receive subscription:") }
        r.record("subscription", lines.map(String.init))
        withExtendedLifetime(token) {}
}
