// SPDX-License-Identifier: Apache-2.0
// Spec memo T5.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_date_values(_ r: Recorder) {
    var values: [Date] = []
    let publisher = Timer.publish(every: 0.05, on: .main, in: .default)
    let subscription = publisher.sink { values.append($0) }
    let before = Date()
    let connection = publisher.connect()
    let reached = ProbeRunLoop.run(until: { values.count >= 4 }, timeout: 0.4)
    let after = Date()
    connection.cancel()
    let gaps = zip(values, values.dropFirst()).map { earlier, later in later.timeIntervalSince(earlier) }
    r.record("inside window", reached && values.allSatisfy { before <= $0 && $0 <= after })
    r.record("nondecreasing", reached && gaps.allSatisfy { $0 >= 0 })
    let mean = gaps.reduce(0, +) / Double(max(1, gaps.count))
    r.record("spacing in range", reached && (0.03...0.1).contains(mean))
    withExtendedLifetime(subscription) {}
}
