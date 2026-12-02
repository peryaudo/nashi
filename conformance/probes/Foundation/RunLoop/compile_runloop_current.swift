// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_runloop_current(_ r: Recorder) {
    let loop: RunLoop = RunLoop.current
    _ = loop
    r.record("compiled", true)
}
