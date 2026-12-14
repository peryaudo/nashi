// SPDX-License-Identifier: Apache-2.0
// Spec memo R17.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_repeating_mode(_ r: Recorder) {
    final class State: @unchecked Sendable {
        private let lock = NSLock()
        private var times: [Date] = []
        var count: Int { lock.withLock { times.count } }
        var first: Date? { lock.withLock { times.first } }
        func append() { lock.withLock { times.append(Date()) } }
    }
    let state = State()

    let loop = RunLoop.main
    let mode = RunLoop.Mode("probe-private")
    let keepAlive = Timer(fire: .distantFuture, interval: 0, repeats: false) { _ in }
    loop.add(keepAlive, forMode: mode)
    defer { keepAlive.invalidate() }

    let link = loop.schedule(after: loop.now.advanced(by: .milliseconds(30)), interval: .milliseconds(50), tolerance: .zero, options: nil) { state.append() }
    _ = loop.run(mode: mode, before: Date(timeIntervalSinceNow: 0.12))
    r.record("private mode", state.count)
    r.record("default mode", ProbeRunLoop.run(until: { state.count > 0 }, timeout: 0.2))
    link.cancel()
}
