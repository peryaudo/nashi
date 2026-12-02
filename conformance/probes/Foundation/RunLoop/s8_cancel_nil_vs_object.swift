// SPDX-License-Identifier: Apache-2.0
// S8: a message scheduled with the argument nil and cancelled with an object, and one scheduled
// with an object and cancelled with nil: whether each is still sent.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var calls = 0
    @objc func take(_ argument: Any?) { calls += 1 }
}

func probe_Foundation_RunLoop_s8_cancel_nil_vs_object(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.s8_cancel_nil_vs_object.A")
    let scheduledNil = Target()
    let scheduledObject = Target()
    let object = NSObject()
    let take = #selector(Target.take(_:))
    RunLoop.current.perform(take, target: scheduledNil, argument: nil, order: 0, modes: [mode])
    RunLoop.current.perform(take, target: scheduledObject, argument: object, order: 0, modes: [mode])
    RunLoop.current.cancelPerform(take, target: scheduledNil, argument: object)
    RunLoop.current.cancelPerform(take, target: scheduledObject, argument: nil)
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.1)
    while (scheduledNil.calls == 0 || scheduledObject.calls == 0) && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("nil_cancelled_with_object", scheduledNil.calls)
    r.record("object_cancelled_with_nil", scheduledObject.calls)
    RunLoop.current.cancelPerformSelectors(withTarget: scheduledNil)
    RunLoop.current.cancelPerformSelectors(withTarget: scheduledObject)
    keep.invalidate()
}
