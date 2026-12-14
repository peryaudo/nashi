// SPDX-License-Identifier: Apache-2.0
// Spec memo T6.
import Foundation
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_timer_mode(_ r: Recorder) {
    let loop = RunLoop.main
    let mode = RunLoop.Mode("probe-private")
    let keepAlive = Timer(fire: .distantFuture, interval: 0, repeats: false) { _ in }
    loop.add(keepAlive, forMode: mode)
    defer { keepAlive.invalidate() }
    var count = 0
    let publisher = Timer.publish(every: 0.05, on: loop, in: .default)
    let subscription = publisher.sink { _ in count += 1 }
    let connection = publisher.connect()
    _ = loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.3))
    r.record("private mode", count)
    r.record("default mode", ProbeRunLoop.run(until: { count > 0 }, timeout: 0.2))
    connection.cancel()
    withExtendedLifetime(subscription) {}
}
