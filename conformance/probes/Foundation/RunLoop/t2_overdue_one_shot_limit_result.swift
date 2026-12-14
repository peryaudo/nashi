// SPDX-License-Identifier: Apache-2.0
// T2: the limit returned for a mode holding one overdue one-shot timer.
import Foundation
import ProbeKit

private func classify(_ date: Date?, due: Date) -> String {
    guard let date else { return "nil" }
    if date == due { return "original" }
    if date == .distantFuture { return "distant_future" }
    return "other"
}

func probe_Foundation_RunLoop_t2_overdue_one_shot_limit_result(_ r: Recorder) {
    let loop = RunLoop.current
    let mode = RunLoop.Mode("probe.RunLoop.t2_overdue_one_shot_limit_result.A")
    let due = Date(timeIntervalSinceReferenceDate: 125)
    let timer = Timer(fire: due, interval: 0, repeats: false) { _ in }
    defer { timer.invalidate() }
    loop.add(timer, forMode: mode)

    // Let the deadline become overdue without processing the mode under test.
    let waitingMode = RunLoop.Mode("probe.RunLoop.t2_overdue_one_shot_limit_result.B")
    let port = Port()
    loop.add(port, forMode: waitingMode)
    let deadline = Date().addingTimeInterval(0.03)
    _ = loop.run(mode: waitingMode, before: deadline)
    loop.remove(port, forMode: waitingMode)

    r.record("first", classify(loop.limitDate(forMode: mode), due: due))
    r.record("second", classify(loop.limitDate(forMode: mode), due: due))
}
