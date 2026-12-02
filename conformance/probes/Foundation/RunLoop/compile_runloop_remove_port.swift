// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_remove_port(_ r: Recorder) {
    let f: (RunLoop) -> (Port, RunLoop.Mode) -> Void = RunLoop.remove(_:forMode:)
    _ = f
    r.record("compiled", true)
}
