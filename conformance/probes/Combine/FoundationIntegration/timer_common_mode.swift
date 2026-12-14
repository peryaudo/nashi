// SPDX-License-Identifier: Apache-2.0
// Spec memo T6.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_common_mode(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.05, on: .main, in: .common)
    var count = 0
    let token = publisher.sink { _ in count += 1 }
    let connection = publisher.connect()
    r.record("default mode received common timer", ProbeRunLoop.run(until: { count > 0 }, timeout: 0.3))
    connection.cancel()
    withExtendedLifetime(token) {}
}
