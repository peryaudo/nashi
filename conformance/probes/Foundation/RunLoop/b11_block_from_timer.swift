// SPDX-License-Identifier: Apache-2.0
// B11: a block queued inside a timer's block for the running mode: whether it runs before that run
// (limit 0.2 seconds ahead) returns.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_b11_block_from_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b11_block_from_timer.A")
    let log = Log()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in
        log.items.append("timer")
        RunLoop.current.perform(inModes: [mode]) { log.items.append("block") }
    }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.add(timer, forMode: mode)
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.2))
    log.items.append("returned")
    let end = Date().addingTimeInterval(0.2)
    while !log.items.contains("block") && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("log", log.items)
    timer.invalidate()
    keep.invalidate()
}
