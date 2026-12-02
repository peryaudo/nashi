// SPDX-License-Identifier: Apache-2.0
// V9: the method of a timer made with a target and a selector receives the timer itself, when the
// loop fires it and when fire() does.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var received: [Timer] = []
    @objc func fired(_ timer: Timer) { received.append(timer) }
}

func probe_Foundation_RunLoop_v9_selector_receives_timer(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.v9_selector_receives_timer.A")
    let loopTarget = Target()
    let fireTarget = Target()
    let byLoop = Timer(timeInterval: 0, target: loopTarget, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    let byFire = Timer(timeInterval: 100, target: fireTarget, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: true)
    RunLoop.current.add(byLoop, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while loopTarget.received.isEmpty && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    byFire.fire()
    r.record("loop_calls", loopTarget.received.count)
    r.record("loop_identical", loopTarget.received.first === byLoop)
    r.record("fire_calls", fireTarget.received.count)
    r.record("fire_identical", fireTarget.received.first === byFire)
    loopTarget.received = []
    fireTarget.received = []
    for t in [byLoop, byFire, keep] { t.invalidate() }
}
