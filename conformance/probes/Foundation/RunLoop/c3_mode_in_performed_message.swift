// SPDX-License-Identifier: Apache-2.0
// C3: currentMode inside a method sent by perform(_:target:argument:order:modes:) for a mode of the
// probe's own.
import Foundation
import ProbeKit

private final class Target: NSObject {
    var seen: [String] = []
    @objc func take(_ argument: Any?) {
        seen.append(RunLoop.current.currentMode?.rawValue ?? "nil")
    }
}

func probe_Foundation_RunLoop_c3_mode_in_performed_message(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.c3_mode_in_performed_message.A")
    let target = Target()
    RunLoop.current.perform(#selector(Target.take(_:)), target: target, argument: nil, order: 0, modes: [mode])
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let end = Date().addingTimeInterval(0.5)
    while target.seen.isEmpty && Date() < end {
        _ = RunLoop.current.run(mode: mode, before: min(end, Date().addingTimeInterval(0.02)))
    }
    r.record("seen", target.seen)
    RunLoop.current.cancelPerformSelectors(withTarget: target)
    keep.invalidate()
}
