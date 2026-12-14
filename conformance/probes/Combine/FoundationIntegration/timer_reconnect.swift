// SPDX-License-Identifier: Apache-2.0
// Spec memo T11.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_reconnect(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.05, on: .main, in: .default)
    var count = 0
    let subscription = publisher.sink { _ in count += 1 }
    let first = publisher.connect()
    r.record("started", ProbeRunLoop.run(until: { count > 0 }, timeout: 0.25))
    first.cancel()
    let before = count
    r.record("after cancel", ProbeRunLoop.run(until: { count > before }, timeout: 0.15))
    let second = publisher.connect()
    r.record("after reconnect", ProbeRunLoop.run(until: { count > before }, timeout: 0.25))
    second.cancel()
    withExtendedLifetime(subscription) {}
}
