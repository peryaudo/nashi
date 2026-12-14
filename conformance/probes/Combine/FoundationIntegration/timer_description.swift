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
    let subscription = String(lines.first ?? "")
    r.record("subscriptionLineCount", lines.count)
    r.record("hasSubscriptionPrefix", subscription.hasPrefix("x: receive subscription: ("))
    r.record("hasTimerInnerType", subscription.contains("TimerPublisher.Inner<"))
    r.record("hasPrintType", subscription.contains("Combine.Publishers.Print<"))
    r.record("hasSinkType", subscription.contains("Combine.Subscribers.Sink<Foundation.Date, Swift.Never>"))
    let contextParts = subscription.split(separator: "unknown context at $", omittingEmptySubsequences: false)
    let hasPrivateContextAddress = contextParts.dropFirst().contains { part in
        guard let first = part.utf8.first else { return false }
        return (48...57).contains(first) || (65...70).contains(first) || (97...102).contains(first)
    }
    r.record("hasPrivateContextAddress", hasPrivateContextAddress)
    withExtendedLifetime(token) {}
}
