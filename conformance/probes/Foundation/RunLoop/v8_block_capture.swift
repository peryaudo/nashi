// SPDX-License-Identifier: Apache-2.0
// V8: an object captured by the block of a timer the probe keeps: released or not after
// invalidate(), and after a nonrepeating timer fired in a run.
import Foundation
import ProbeKit

private final class Captured: @unchecked Sendable {
    var calls = 0
}

func probe_Foundation_RunLoop_v8_block_capture(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v8_block_capture.A")
    weak var weakInvalidated: Captured?
    weak var weakFired: Captured?
    var invalidated: Timer?
    var fired: Timer?
    autoreleasepool {
        let a = Captured()
        weakInvalidated = a
        invalidated = Timer(timeInterval: 5, repeats: true) { _ in a.calls += 1 }
        let b = Captured()
        weakFired = b
        let made = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in b.calls += 1 }
        fired = made
        RunLoop.current.add(made, forMode: mode)
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    autoreleasepool {
        invalidated?.invalidate()
        let end = Date().addingTimeInterval(0.3)
        while (weakFired?.calls ?? 1) == 0 && Date() < end {
            _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
        }
    }
    r.record("after_invalidate_alive", weakInvalidated != nil)
    r.record("after_fired_alive", weakFired != nil)
    r.record("fired_timer_valid", fired?.isValid ?? true)
    invalidated = nil
    fired?.invalidate()
    keep.invalidate()
}
