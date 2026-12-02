// SPDX-License-Identifier: Apache-2.0
// S6: the target and the argument of a scheduled message, after the probe dropped its references
// and cancelPerform(_:target:argument:) cancelled the message: released or not.
import Foundation
import ProbeKit

private final class Target: NSObject {
    @objc func take(_ argument: Any?) {}
}

private final class Argument: NSObject {}

func probe_Foundation_RunLoop_s6_refs_released_on_cancel(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s6_refs_released_on_cancel.A")
    weak var weakTarget: Target?
    weak var weakArgument: Argument?
    autoreleasepool {
        let target = Target()
        let argument = Argument()
        weakTarget = target
        weakArgument = argument
        RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: argument, order: 0, modes: [mode])
    }
    r.record("target_alive_before_cancel", weakTarget != nil)
    autoreleasepool {
        if let target = weakTarget, let argument = weakArgument {
            RunLoop.current.cancelPerform(#selector(Target.take(_:)), target: target, argument: argument)
        }
    }
    r.record("target_alive_after_cancel", weakTarget != nil)
    r.record("argument_alive_after_cancel", weakArgument != nil)
}
