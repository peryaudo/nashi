// SPDX-License-Identifier: Apache-2.0
// B10: a block queued for a mode and a timer of that mode with a past fire date, both ready when a
// run starts: the order in the log.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_b10_block_and_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b10_block_and_timer.A")
    let log = Log()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 0), interval: 0, repeats: false) { _ in log.items.append("timer") }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.perform(inModes: [mode]) { log.items.append("block") }
    RunLoop.current.add(timer, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < 2 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("order", log.items)
    timer.invalidate()
    keep.invalidate()
}
