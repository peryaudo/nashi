// SPDX-License-Identifier: Apache-2.0
// Spec memo T13.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_negative_interval(_ r: Recorder) {
    var count = 0
    let publisher = Timer.publish(every: -0.25, on: .main, in: .default)
    let subscription = publisher.prefix(5).sink { _ in count += 1 }
    let connection = publisher.connect()
    _ = ProbeRunLoop.run(until: { count == 5 }, timeout: 0.2)
    connection.cancel()
    r.record("count", count)
    withExtendedLifetime(subscription) {}
}
