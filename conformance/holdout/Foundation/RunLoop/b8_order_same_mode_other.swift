// SPDX-License-Identifier: Apache-2.0
// B8 with other inputs: five blocks queued one after the other for one mode: the order they run in.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_b8_order_same_mode_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b8_order_same_mode_other.Z")
    let log = Log()
    for name in ["e", "d", "c", "b", "a"] {
        RunLoop.current.perform(inModes: [mode]) { log.items.append(name) }
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < 5 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("order", log.items)
    keep.invalidate()
}
