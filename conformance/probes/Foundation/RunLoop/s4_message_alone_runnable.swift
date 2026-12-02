// SPDX-License-Identifier: Apache-2.0
// S4 (as B6): whether a scheduled message alone makes a mode runnable: a mode of the probe's own
// that holds nothing, one message scheduled for it, run with a limit 0.05 seconds ahead.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s4_message_alone_runnable(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s4_message_alone_runnable.A")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [mode])
    r.record("result", RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.05)))
    r.record("calls", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
}
