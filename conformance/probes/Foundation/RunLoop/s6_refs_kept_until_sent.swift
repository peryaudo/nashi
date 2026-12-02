// SPDX-License-Identifier: Apache-2.0
// S6: the target and the argument of a scheduled message are kept alive after the probe dropped its
// references and before the message is sent, and released after it was sent.
import Foundation
import ProbeKit

private final class Log: @unchecked Sendable {
    var calls = 0
}

private final class Target: NSObject {
    let log: Log
    init(log: Log) { self.log = log }
    @objc func take(_ argument: Any?) { log.calls += 1 }
}

private final class Argument: NSObject {}

func probe_Foundation_RunLoop_s6_refs_kept_until_sent(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s6_refs_kept_until_sent.A")
    let log = Log()
    weak var weakTarget: Target?
    weak var weakArgument: Argument?
    autoreleasepool {
        let target = Target(log: log)
        let argument = Argument()
        weakTarget = target
        weakArgument = argument
        RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: argument, order: 0, modes: [mode])
    }
    r.record("target_alive_before_send", weakTarget != nil)
    r.record("argument_alive_before_send", weakArgument != nil)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    autoreleasepool {
        let end = Date().addingTimeInterval(0.3)
        while log.calls == 0 && Date() < end {
            _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
        }
    }
    r.record("calls", log.calls)
    r.record("target_alive_after_send", weakTarget != nil)
    r.record("argument_alive_after_send", weakArgument != nil)
    keep.invalidate()
}
