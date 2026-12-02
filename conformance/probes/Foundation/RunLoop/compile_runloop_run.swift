// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_run(_ r: Recorder) {
    let f: (RunLoop) -> () -> Void = RunLoop.run
    _ = f
    r.record("compiled", true)
}
