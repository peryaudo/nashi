// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_limitDate(_ r: Recorder) {
    let f: (RunLoop) -> (RunLoop.Mode) -> Date? = RunLoop.limitDate(forMode:)
    _ = f
    r.record("compiled", true)
}
