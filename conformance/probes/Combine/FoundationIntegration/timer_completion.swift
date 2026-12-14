// SPDX-License-Identifier: Apache-2.0
// Spec memo T14.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_completion(_ r: Recorder) {
    var finished = false
    var count = 0
    let publisher = Timer.publish(every: 0.05, on: .main, in: .default)
    let subscription = publisher.sink(receiveCompletion: { _ in finished = true }, receiveValue: { _ in count += 1 })
    let connection = publisher.connect()
    r.record("started", ProbeRunLoop.run(until: { count >= 2 }, timeout: 0.25))
    connection.cancel()
    r.record("finished", finished)
    withExtendedLifetime(subscription) {}
}
