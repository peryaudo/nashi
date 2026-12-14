// SPDX-License-Identifier: Apache-2.0
// Spec memo T8.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_two_subscribers(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.05, on: .main, in: .default)
    var first: [Date] = []
    var second: [Date] = []
    let a = publisher.sink { first.append($0) }
    let b = publisher.sink { second.append($0) }
    let connection = publisher.connect()
    let reached = ProbeRunLoop.run(until: { first.count >= 3 && second.count >= 3 }, timeout: 0.4)
    connection.cancel()
    r.record("first received three", first.count >= 3)
    r.record("second received three", second.count >= 3)
    r.record("matching dates", reached && Array(first.prefix(3)) == Array(second.prefix(3)))
    withExtendedLifetime((a, b)) {}
}
