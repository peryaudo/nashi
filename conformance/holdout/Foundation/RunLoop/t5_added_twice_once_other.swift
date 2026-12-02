// SPDX-License-Identifier: Apache-2.0
// T5 with other inputs: a due nonrepeating timer made with a selector, added three times to one
// mode, fires once.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var fired = 0
    @objc func fired(_ timer: Timer) { fired += 1 }
}

func probe_Foundation_RunLoop_t5_added_twice_once_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.t5_added_twice_once_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 60), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    for _ in 0..<3 { RunLoop.current.add(timer, forMode: mode) }
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.12)
    while Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("fired", target.fired)
    timer.invalidate()
    keep.invalidate()
}
