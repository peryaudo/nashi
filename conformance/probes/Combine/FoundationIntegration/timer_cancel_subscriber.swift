// SPDX-License-Identifier: Apache-2.0
// Spec memo T9.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_cancel_subscriber(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.05, on: .main, in: .default)
    var remaining = 0
    let first = publisher.sink { _ in }
    let second = publisher.sink { _ in remaining += 1 }
    let connection = publisher.connect()
    r.record("started", ProbeRunLoop.run(until: { remaining >= 2 }, timeout: 0.3))
    first.cancel()
    let before = remaining
    r.record("second continues", ProbeRunLoop.run(until: { remaining > before }, timeout: 0.2))
    connection.cancel()
    withExtendedLifetime(second) {}
}
