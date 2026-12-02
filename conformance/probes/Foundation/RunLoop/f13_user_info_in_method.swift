// SPDX-License-Identifier: Apache-2.0
// F13: userInfo read in the timer's own method is the object the timer was made with, for a timer
// made with scheduledTimer and one made with init(fireAt:...).
import Foundation
import ProbeKit

private final class Target: NSObject {
    var seen: [Bool] = []
    let expected: AnyObject
    init(expected: AnyObject) { self.expected = expected }
    @objc func fired(_ timer: Timer) {
        seen.append((timer.userInfo as AnyObject?) === expected)
    }
}

func probe_Foundation_RunLoop_f13_user_info_in_method(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.f13_user_info_in_method.A")
    let info = NSObject()
    let target = Target(expected: info)
    let scheduled = Timer.scheduledTimer(timeInterval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: false)
    let made = Timer(fireAt: Date(timeIntervalSinceReferenceDate: 0), interval: 0, target: target, selector: #selector(Target.fired(_:)), userInfo: info, repeats: false)
    RunLoop.current.add(made, forMode: mode)
    ProbeRunLoop.run(until: { target.seen.count >= 1 }, timeout: 0.3)
    let end = Date().addingTimeInterval(0.3)
    while target.seen.count < 2 && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("seen", target.seen)
    scheduled.invalidate()
    made.invalidate()
}
