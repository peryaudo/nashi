// SPDX-License-Identifier: Apache-2.0
// V8: a nonrepeating timer added to a mode and not referenced by the probe, after it fired and one
// more run of its mode with a limit 0.05 seconds ahead: released or not.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_v8_fired_timer_released(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v8_fired_timer_released.A")
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let log = Log()
    weak var weakTimer: Timer?
    autoreleasepool {
        let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
        weakTimer = timer
        RunLoop.current.add(timer, forMode: mode)
    }
    autoreleasepool {
        let end = Date().addingTimeInterval(0.3)
        while log.fired == 0 && Date() < end {
            _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
        }
        _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05))
    }
    r.record("fired", log.fired)
    r.record("alive", weakTimer != nil)
    weakTimer?.invalidate()
    keep.invalidate()
}
