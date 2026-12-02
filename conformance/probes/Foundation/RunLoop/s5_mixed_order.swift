// SPDX-License-Identifier: Apache-2.0
// S5: a message, a block, and a timer with a past fire date, ready together in one mode: the order
// in the log, set up message-block-timer in one mode and timer-block-message in another.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var items: [String] = []
}

private final class Target: NSObject {
    let log: Log
    init(log: Log) { self.log = log }
    @objc func take(_ argument: Any?) { log.items.append("message") }
}

private func drain(_ mode: RunLoop.Mode, _ log: Log) {
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while log.items.count < 3 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    keep.invalidate()
}

func probe_Foundation_RunLoop_s5_mixed_order(_ r: Recorder) {
    let a = RunLoop.Mode("probe.RunLoop.s5_mixed_order.A")
    let b = RunLoop.Mode("probe.RunLoop.s5_mixed_order.B")
    let first = Log()
    let second = Log()
    let targetA = Target(log: first)
    let targetB = Target(log: second)
    let past = Date(timeIntervalSinceReferenceDate: 0)
    RunLoop.current.perform(#selector(Target.take(_:)), target: targetA, argument: nil, order: 0, modes: [a])
    RunLoop.current.perform(inModes: [a]) { first.items.append("block") }
    let timerA = Timer(fire: past, interval: 0, repeats: false) { _ in first.items.append("timer") }
    RunLoop.current.add(timerA, forMode: a)
    drain(a, first)
    let timerB = Timer(fire: past, interval: 0, repeats: false) { _ in second.items.append("timer") }
    RunLoop.current.add(timerB, forMode: b)
    RunLoop.current.perform(inModes: [b]) { second.items.append("block") }
    RunLoop.current.perform(#selector(Target.take(_:)), target: targetB, argument: nil, order: 0, modes: [b])
    drain(b, second)
    r.record("message_block_timer", first.items)
    r.record("timer_block_message", second.items)
    RunLoop.current.cancelPerformSelectors(withTarget: targetA)
    RunLoop.current.cancelPerformSelectors(withTarget: targetB)
    timerA.invalidate()
    timerB.invalidate()
}
