// SPDX-License-Identifier: Apache-2.0
// Spec memo T10.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_connect_twice(_ r: Recorder) {
    let publisher = Timer.publish(every: 0.08, on: .main, in: .default)
    var count = 0
    let subscription = publisher.sink { _ in count += 1 }
    let first = publisher.connect()
    let second = publisher.connect()
    r.record("same connection", (first as AnyObject) === (second as AnyObject))
    _ = ProbeRunLoop.run(until: { count > 0 }, timeout: 0.3)
    ProbeRunLoop.turn(3)
    r.record("first firing delivered once", count == 1)
    first.cancel()
    second.cancel()
    withExtendedLifetime(subscription) {}
}
