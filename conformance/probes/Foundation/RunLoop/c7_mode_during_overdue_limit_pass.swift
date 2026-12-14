// SPDX-License-Identifier: Apache-2.0
// C7: the mode seen by an overdue timer during the limit pass.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var modes: [String] = []
}

func probe_Foundation_RunLoop_c7_mode_during_overdue_limit_pass(_ r: Recorder) {
    let loop = RunLoop.current
    let mode = RunLoop.Mode("probe.RunLoop.c7_mode_during_overdue_limit_pass.A")
    let log = Log()
    let due = Date(timeIntervalSinceReferenceDate: 125)
    let timer = Timer(fire: due, interval: 0, repeats: false) { _ in
        log.modes.append(RunLoop.current.currentMode?.rawValue ?? "nil")
    }
    defer { timer.invalidate() }
    loop.add(timer, forMode: mode)

    // Let the deadline become overdue without processing the mode under test.
    let waitingMode = RunLoop.Mode("probe.RunLoop.c7_mode_during_overdue_limit_pass.B")
    let port = Port()
    loop.add(port, forMode: waitingMode)
    let deadline = Date().addingTimeInterval(0.03)
    _ = loop.run(mode: waitingMode, before: deadline)
    loop.remove(port, forMode: waitingMode)

    _ = loop.limitDate(forMode: mode)
    r.record("callback_modes", log.modes)
}
