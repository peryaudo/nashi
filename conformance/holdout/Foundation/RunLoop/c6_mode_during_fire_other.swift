// SPDX-License-Identifier: Apache-2.0
// C6 with other inputs: currentMode inside the method of a repeating timer made with a selector,
// run because the probe called fire(), equals the value read just before fire().
import Foundation
import ProbeKit

private final class Target: NSObject {
    var inside: [RunLoop.Mode?] = []
    @objc func fired(_ timer: Timer) { inside.append(RunLoop.current.currentMode) }
}

func probe_Foundation_RunLoop_c6_mode_during_fire_other(_ r: Recorder) {
    let target = Target()
    let timer = Timer(timeInterval: 50, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    let before = RunLoop.current.currentMode
    timer.fire()
    r.record("calls", target.inside.count)
    r.record("same_as_before", target.inside.first.map { $0 == before } ?? false)
    timer.invalidate()
}
