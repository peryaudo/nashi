// SPDX-License-Identifier: Apache-2.0
// P7: a due timer in a mode that also holds a port fires in a run of that mode.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var fired = 0
}

func probe_Foundation_RunLoop_p7_timer_with_port(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.p7_timer_with_port.A")
    let port = Port()
    let log = Log()
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.fired += 1 }
    RunLoop.current.add(port, forMode: mode)
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("fired", log.fired)
    timer.invalidate()
    RunLoop.current.remove(port, forMode: mode)
}
