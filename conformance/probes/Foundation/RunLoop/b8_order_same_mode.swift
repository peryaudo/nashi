// SPDX-License-Identifier: Apache-2.0
// B8: three blocks queued one after the other for one mode: the order they run in.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_b8_order_same_mode(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.b8_order_same_mode.A")
    let log = Log()
    for name in ["1", "2", "3"] {
        RunLoop.current.perform(inModes: [mode]) { log.items.append(name) }
    }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < 3 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("order", log.items)
    keep.invalidate()
}
