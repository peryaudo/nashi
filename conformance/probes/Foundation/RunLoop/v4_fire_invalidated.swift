// SPDX-License-Identifier: Apache-2.0
// V4: fire() on invalidated timers, repeating and not, with a block and with a selector: the calls
// of each.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls: [String: Int] = [:]
}

private final class Target: NSObject {
    var calls = 0
    @objc func fired(_ timer: Timer) { calls += 1 }
}

func probe_Foundation_RunLoop_v4_fire_invalidated(_ r: Recorder) {
    let date = Date(timeIntervalSinceReferenceDate: 4_000_000_000)
    let log = Log()
    let repeatingTarget = Target()
    let onceTarget = Target()
    let repeatingBlock = Timer(fire: date, interval: 5, repeats: true) { _ in log.calls["repeating", default: 0] += 1 }
    let onceBlock = Timer(fire: date, interval: 0, repeats: false) { _ in log.calls["once", default: 0] += 1 }
    let repeatingSelector = Timer(fireAt: date, interval: 5, target: repeatingTarget, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    let onceSelector = Timer(fireAt: date, interval: 0, target: onceTarget, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    for t in [repeatingBlock, onceBlock, repeatingSelector, onceSelector] {
        t.invalidate()
        t.fire()
    }
    r.record("repeating_block", log.calls["repeating", default: 0])
    r.record("nonrepeating_block", log.calls["once", default: 0])
    r.record("repeating_selector", repeatingTarget.calls)
    r.record("nonrepeating_selector", onceTarget.calls)
}
