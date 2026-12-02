// SPDX-License-Identifier: Apache-2.0
// V5: fire() called once from inside the block of a repeating timer that the loop fired: the calls
// and the order of entries and exits.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
    var calls = 0
    var refired = false
}

func probe_Foundation_RunLoop_v5_fire_inside_own_block(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v5_fire_inside_own_block.A")
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 1000, repeats: true) { t in
        log.calls += 1
        let n = log.calls
        log.items.append("enter\(n)")
        if !log.refired {
            log.refired = true
            t.fire()
        }
        log.items.append("exit\(n)")
    }
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.calls == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("calls", log.calls)
    r.record("log", log.items)
    timer.invalidate()
}
