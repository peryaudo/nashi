// SPDX-License-Identifier: Apache-2.0
// E12 (E6): acceptInput(forMode:before:) on a mode holding a due nonrepeating timer and one never
// due, limit 0.4 seconds ahead: the firings and (margin) whether it came back before the limit.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_e12_accept_input_due_with_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.e12_accept_input_due_with_other.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    let other = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.add(other, forMode: mode)
    let limit = Date().addingTimeInterval(0.4)
    RunLoop.current.acceptInput(forMode: mode, before: limit)
    r.record("returned_before_limit", Date() < limit)
    r.record("fired", log.fired)
    timer.invalidate()
    other.invalidate()
}
