// SPDX-License-Identifier: Apache-2.0
// C4: currentMode read after run(mode:before:) returned equals the value read before the call.
// The value itself depends on how the host calls the probe and is not recorded.
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_c4_mode_around_run(_ r: Recorder) {
    let mode = RunLoop.Mode("probe.RunLoop.c4_mode_around_run.A")
    let keep = Timer(fire: Date(timeIntervalSinceReferenceDate: 4_000_000_000), interval: 0, repeats: false) { _ in }
    RunLoop.current.add(keep, forMode: mode)
    let before = RunLoop.current.currentMode
    _ = RunLoop.current.run(mode: mode, before: Date().addingTimeInterval(0.02))
    let after = RunLoop.current.currentMode
    r.record("same_after_run", before == after)
    r.record("after_is_own_mode", after == mode)
    keep.invalidate()
}
