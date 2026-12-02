// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_run_until(_ r: Recorder) {
    let f: (RunLoop) -> (Date) -> Void = RunLoop.run(until:)
    _ = f
    r.record("compiled", true)
}
