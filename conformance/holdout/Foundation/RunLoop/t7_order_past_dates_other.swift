// SPDX-License-Identifier: Apache-2.0
// T7 with other inputs: three timers due at once in one mode with past fire dates, added in the
// order middle, latest, earliest: the order in which they fire.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

func probe_Foundation_RunLoop_t7_order_past_dates_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t7_order_past_dates_other.Z")
    let log = Log()
    let middle = Timer(fire: Date(timeIntervalSinceReferenceDate: 5000), interval: 0, repeats: false) { _ in log.items.append("F2") }
    let latest = Timer(fire: Date(timeIntervalSinceReferenceDate: 9000), interval: 0, repeats: false) { _ in log.items.append("F3") }
    let earliest = Timer(fire: Date(timeIntervalSinceReferenceDate: 10), interval: 0, repeats: false) { _ in log.items.append("F1") }
    for t in [middle, latest, earliest] { RunLoop.current.add(t, forMode: mode) }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < 3 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("order", log.items)
    for t in [middle, latest, earliest, keep] { t.invalidate() }
}
