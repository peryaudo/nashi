// SPDX-License-Identifier: Apache-2.0
// B12 with other inputs: an object captured by a block queued with perform(_:), read through a weak
// reference before and after the block ran in a run of the default mode.
import Foundation
import ProbeKit

private final class Captured: @unchecked Sendable {
    var calls = 0
}

private final class Log: @unchecked Sendable {
    var ran = false
}

func probe_Foundation_RunLoop_b12_block_capture_released_other(_ r: Recorder) {
    let log = Log()
    weak var weakCaptured: Captured?
    autoreleasepool {
        let captured = Captured()
        weakCaptured = captured
        RunLoop.current.perform {
            captured.calls += 1
            log.ran = true
        }
    }
    r.record("alive_before_run", weakCaptured != nil)
    autoreleasepool {
        ProbeRunLoop.run(until: { log.ran }, timeout: 0.3)
    }
    r.record("ran", log.ran)
    r.record("alive_after_run", weakCaptured != nil)
}
