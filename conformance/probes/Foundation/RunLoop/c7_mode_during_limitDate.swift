// SPDX-License-Identifier: Apache-2.0
// C7: if the pass that limitDate(forMode:) makes fires a timer that is due, the mode its block sees.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var seen: [String] = []
}

func probe_Foundation_RunLoop_c7_mode_during_limitDate(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.c7_mode_during_limitDate.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        log.seen.append(RunLoop.current.currentMode?.rawValue ?? "nil")
    }
    RunLoop.current.add(timer, forMode: mode)
    _ = RunLoop.current.limitDate(forMode: mode)
    r.record("seen", log.seen)
    timer.invalidate()
}
