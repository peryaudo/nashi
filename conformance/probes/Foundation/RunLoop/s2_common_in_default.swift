// SPDX-License-Identifier: Apache-2.0
// S2: a message scheduled for [.common]: whether it is sent in a run of the default mode.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s2_common_in_default(_ r: Recorder) {
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [.common])
    ProbeRunLoop.run(until: { target.calls > 0 }, timeout: 0.3)
    r.record("calls", target.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
}
