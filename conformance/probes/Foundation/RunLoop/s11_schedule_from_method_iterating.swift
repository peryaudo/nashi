// SPDX-License-Identifier: Apache-2.0
// S11: a message scheduled from inside a performed method, for the mode that is running, in a mode
// that also holds a repeating timer with the interval 0.01 whose firings make the loop go round
// while the call lasts: whether it is sent within the same call of run(mode:before:) (limit 0.2
// seconds ahead).
import Foundation
import ProbeKit

private final class Target: NSObject {
    var log: [String] = []
    var mode = RunLoop.Mode("unset")
    @objc func first(_ argument: Any?) {
        log.append("first")
        RunLoop.current.perform(#selector(Target.second(_:)), target: self, argument: nil, order: 0, modes: [mode])
    }
    @objc func second(_ argument: Any?) { log.append("second") }
}

private final class Ticks: @unchecked Sendable {
    var count = 0
}

func probe_Foundation_RunLoop_s11_schedule_from_method_iterating(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s11_schedule_from_method_iterating.A")
    let target = Target()
    target.mode = mode
    let ticks = Ticks()
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    let tick = Timer(timeInterval: 0.01, repeats: true) { _ in ticks.count += 1 }
    RunLoop.current.add(keep, forMode: mode)
    RunLoop.current.add(tick, forMode: mode)
    RunLoop.current.perform(#selector(Target.first(_:)), target: target, argument: nil, order: 0, modes: [mode])
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.2))
    tick.invalidate()
    target.log.append("returned")
    let end = Date().addingTimeInterval(0.2)
    while !target.log.contains("second") && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("log", target.log)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
