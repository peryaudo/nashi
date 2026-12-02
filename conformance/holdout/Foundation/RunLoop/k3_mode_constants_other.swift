// SPDX-License-Identifier: Apache-2.0
// K3 with other inputs: a mode declared as a static constant in an extension of RunLoop.Mode, made
// with init(rawValue:), holds a timer made with a target and a selector that fires in a run of it.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

extension RunLoop.Mode {
    fileprivate static let probeK3Other = RunLoop.Mode(rawValue: "probe.RunLoop.k3_mode_constants_other.A")
}

func probe_Foundation_RunLoop_k3_mode_constants_other(_ r: Recorder) {
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 500), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: .probeK3Other)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: .probeK3Other)
    let end = Date().addingTimeInterval(0.5)
    while target.fired == 0 && Date() < end {
        _ = RunLoop.current.run(mode: .probeK3Other, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("extension_constant_fired", target.fired)
    timer.invalidate()
    keep.invalidate()
}
