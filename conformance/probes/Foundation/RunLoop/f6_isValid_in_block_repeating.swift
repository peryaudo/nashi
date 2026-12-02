// SPDX-License-Identifier: Apache-2.0
// F6: isValid of a repeating timer read inside its own block during a firing by the loop, and
// after the run.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var inside: [Bool] = []
}

func probe_Foundation_RunLoop_f6_isValid_in_block_repeating(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f6_isValid_in_block_repeating.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 1000, repeats: true) { t in log.inside.append(t.isValid) }
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.inside.isEmpty && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("inside", log.inside)
    r.record("after", timer.isValid)
    timer.invalidate()
}
