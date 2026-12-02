// SPDX-License-Identifier: Apache-2.0
// C3: currentMode inside the block of a timer that fires in a run of a mode of the probe's own.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var seen: [String] = []
}

func probe_Foundation_RunLoop_c3_mode_in_timer_block(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.c3_mode_in_timer_block.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        log.seen.append(RunLoop.current.currentMode?.rawValue ?? "nil")
    }
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.5)
    while log.seen.isEmpty && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("seen", log.seen)
    timer.invalidate()
    keep.invalidate()
}
