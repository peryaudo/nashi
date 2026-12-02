// SPDX-License-Identifier: Apache-2.0
// F6 with other inputs: isValid of a nonrepeating timer made with a selector, read in its own method
// during a firing by the loop, and after the run.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var inside: [Bool] = []
    @objc func fired(_ timer: Timer) { inside.append(timer.isValid) }
}

func probe_Foundation_RunLoop_f6_isValid_in_block_nonrepeating_other(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f6_isValid_in_block_nonrepeating_other.Z")
    let target = Target()
    let timer = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 333), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: nil, repeats: false)
    RunLoop.current.add(timer, forMode: mode)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 3_900_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.3)
    while target.inside.isEmpty && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("inside", target.inside)
    r.record("after", timer.isValid)
    timer.invalidate()
    keep.invalidate()
}
