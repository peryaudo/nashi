// SPDX-License-Identifier: Apache-2.0
// T7: two timers due at once in one mode, with past fire dates F1 < F2, added F2 first: the order
// in which they fire.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_t7_order_past_dates(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t7_order_past_dates.A")
    let log = Log()
    let late = Timer(fire: Date(timeIntervalSinceReferenceDate: 2000), interval: 0, repeats: false) { _ in log.items.append("F2") }
    let early = Timer(fire: Date(timeIntervalSinceReferenceDate: 1000), interval: 0, repeats: false) { _ in log.items.append("F1") }
    RunLoop.current.add(late, forMode: mode)
    RunLoop.current.add(early, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < 2 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("order", log.items)
    for t in [late, early, keep] { t.invalidate() }
}
