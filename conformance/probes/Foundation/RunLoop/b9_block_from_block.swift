// SPDX-License-Identifier: Apache-2.0
// B9: a block queued from inside a running block for the same mode: whether it runs within the same
// call of run(mode:before:) (limit 0.2 seconds ahead) or needs another call.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_b9_block_from_block(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b9_block_from_block.A")
    let log = Log()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.perform(inModes: [mode]) {
        log.items.append("outer")
        RunLoop.current.perform(inModes: [mode]) { log.items.append("inner") }
    }
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.2))
    log.items.append("returned")
    let end = Date().addingTimeInterval(0.2)
    while !log.items.contains("inner") && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("log", log.items)
    keep.invalidate()
}
