// SPDX-License-Identifier: Apache-2.0
// Spec memo R20.
import Foundation
import Dispatch
import Combine
import ProbeKit

@MainActor
func probe_Combine_FoundationIntegration_run_loop_alternate_debounce(_ r: Recorder) {
    let subject = PassthroughSubject<Int, Never>()
    var values: [Int] = []
    var delivered: Date?
    let link = subject.debounce(for: .milliseconds(100), scheduler: RunLoop.main).sink {
        values.append($0)
        delivered = Date()
    }
    subject.send(10)
    ProbeRunLoop.run(for: 0.02)
    subject.send(21)
    ProbeRunLoop.run(for: 0.02)
    let beforeLast = Date()
    subject.send(32)
    _ = ProbeRunLoop.run(until: { !values.isEmpty }, timeout: 0.3)
    r.record("values", values)
    r.record("last delivery in bounds", delivered.map { (0.08...0.3).contains($0.timeIntervalSince(beforeLast)) })
    link.cancel()
}
