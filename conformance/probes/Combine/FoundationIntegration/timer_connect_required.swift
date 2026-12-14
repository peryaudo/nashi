// SPDX-License-Identifier: Apache-2.0
// Spec memo T3.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_connect_required(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.05, on: .main, in: .default)
    var count = 0
    let subscription = publisher.sink { _ in count += 1 }
    ProbeRunLoop.run(for: 0.3)
    r.record("before connect", count)
    let connection = publisher.connect()
    r.record("after connect", ProbeRunLoop.run(until: { count >= 3 }, timeout: 0.3))
    connection.cancel()
    withExtendedLifetime(subscription) {}
}
