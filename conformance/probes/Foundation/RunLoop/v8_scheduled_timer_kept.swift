// SPDX-License-Identifier: Apache-2.0
// V8: a timer added to a mode is kept alive by the loop after the probe dropped its reference; after
// invalidate() and one more run of its mode with a limit 0.05 seconds ahead, whether it is released.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_v8_scheduled_timer_kept(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v8_scheduled_timer_kept.A")
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    weak var weakTimer: Timer?
    autoreleasepool {
        let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 5, repeats: true) { _ in }
        weakTimer = timer
        RunLoop.current.add(timer, forMode: mode)
    }
    r.record("alive_while_scheduled", weakTimer != nil)
    autoreleasepool {
        weakTimer?.invalidate()
        _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05))
    }
    r.record("alive_after_invalidate_and_run", weakTimer != nil)
    keep.invalidate()
}
