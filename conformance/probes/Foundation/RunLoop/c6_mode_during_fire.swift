// SPDX-License-Identifier: Apache-2.0
// C6: currentMode inside a block that runs because the probe called fire() itself, outside any run
// of its own, equals the value read just before fire().
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var inside: RunLoop.Mode?
    var calls = 0
}

func probe_Foundation_RunLoop_c6_mode_during_fire(_ r: Recorder) {
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in
        log.inside = RunLoop.current.currentMode
        log.calls += 1
    }
    let before = RunLoop.current.currentMode
    timer.fire()
    r.record("calls", log.calls)
    r.record("same_as_before", log.inside == before)
    timer.invalidate()
}
