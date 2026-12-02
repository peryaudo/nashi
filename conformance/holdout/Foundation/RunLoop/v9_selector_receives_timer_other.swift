// SPDX-License-Identifier: Apache-2.0
// V9 with other inputs: the method of a timer made with scheduledTimer and a selector receives the
// timer itself when the loop fires it, and the method of a timer made with init(fireAt:...)
// receives it when fire() does.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [Timer] = []
    @objc func fired(_ timer: Timer) { received.append(timer) }
}

func probe_Foundation_RunLoop_v9_selector_receives_timer_other(_ r: Recorder) {
    let loopTarget = Target()
    let fireTarget = Target()
    let byLoop = Timer.scheduledTimer(timeInterval: 0, target: loopTarget, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    let byFire = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 3_500_000_000), interval: 0, target: fireTarget, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    ProbeRunLoop.run(until: { !loopTarget.received.isEmpty }, timeout: 0.3)
    byFire.fire()
    r.record("loop_calls", loopTarget.received.count)
    r.record("loop_identical", loopTarget.received.first === byLoop)
    r.record("fire_calls", fireTarget.received.count)
    r.record("fire_identical", fireTarget.received.first === byFire)
    loopTarget.received = []
    fireTarget.received = []
    byLoop.invalidate()
    byFire.invalidate()
}
