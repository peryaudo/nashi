// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_run_mode_before(_ r: Recorder) {
    let f: (RunLoop) -> (RunLoop.Mode, Date) -> Bool = RunLoop.run(mode:before:)
    _ = f
    r.record("compiled", true)
}
