// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_acceptInput(_ r: Recorder) {
    let f: (RunLoop) -> (RunLoop.Mode, Date) -> Void = RunLoop.acceptInput(forMode:before:)
    _ = f
    r.record("compiled", true)
}
