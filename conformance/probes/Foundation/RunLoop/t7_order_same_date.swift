// SPDX-License-Identifier: Apache-2.0
// T7: two timers due at once with the same past fire date, added X then Y to one mode and Y then X
// to another: the order in which they fire in each.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

private func runUntil(_ mode: RunLoop.Mode, _ log: Log, count: Int) {
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < count && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
}

func probe_Foundation_RunLoop_t7_order_same_date(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.t7_order_same_date.A")
    let b = RunLoop.Mode("probe.RunLoop.t7_order_same_date.B")
    let date = Date(timeIntervalSinceReferenceDate: 1000)
    let first = Log()
    let second = Log()
    let x1 = Timer(fire: date, interval: 0, repeats: false) { _ in first.items.append("X") }
    let y1 = Timer(fire: date, interval: 0, repeats: false) { _ in first.items.append("Y") }
    RunLoop.current.add(x1, forMode: a)
    RunLoop.current.add(y1, forMode: a)
    runUntil(a, first, count: 2)
    let x2 = Timer(fire: date, interval: 0, repeats: false) { _ in second.items.append("X") }
    let y2 = Timer(fire: date, interval: 0, repeats: false) { _ in second.items.append("Y") }
    RunLoop.current.add(y2, forMode: b)
    RunLoop.current.add(x2, forMode: b)
    runUntil(b, second, count: 2)
    r.record("added_x_then_y", first.items)
    r.record("added_y_then_x", second.items)
    for t in [x1, y1, x2, y2] { t.invalidate() }
}
