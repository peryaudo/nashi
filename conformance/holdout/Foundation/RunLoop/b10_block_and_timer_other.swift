// SPDX-License-Identifier: Apache-2.0
// B10 with other inputs: a timer with a past fire date added to a mode before a block is queued for
// it, both ready when a run starts: the order in the log.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_b10_block_and_timer_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b10_block_and_timer_other.Z")
    let log = Log()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    let timer = Timer(fire: Date(timeIntervalSinceReferenceDate: 400), interval: 0, repeats: false) { _ in log.items.append("timer") }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.add(timer, forMode: mode)
    RunLoop.current.perform(inModes: [mode]) { log.items.append("block") }
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < 2 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("order", log.items)
    timer.invalidate()
    keep.invalidate()
}
