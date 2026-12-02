// SPDX-License-Identifier: Apache-2.0
// B12: an object captured by a queued block, read through a weak reference after the block ran and
// the probe dropped its reference.
import Foundation
import ProbeKit

private final class Captured: @unchecked Sendable {
    var calls = 0
}

private final class Log: @unchecked Sendable {
    var ran = false
}

func probe_Foundation_RunLoop_b12_block_capture_released(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b12_block_capture_released.A")
    let log = Log()
    weak var weakCaptured: Captured?
    autoreleasepool {
        let captured = Captured()
        weakCaptured = captured
        RunLoop.current.perform(inModes: [mode]) {
            captured.calls += 1
            log.ran = true
        }
    }
    r.record("alive_before_run", weakCaptured != nil)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    autoreleasepool {
        let end = Date().addingTimeInterval(0.3)
        while !log.ran && Date() < end {
            _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
        }
    }
    r.record("ran", log.ran)
    r.record("alive_after_run", weakCaptured != nil)
    keep.invalidate()
}
