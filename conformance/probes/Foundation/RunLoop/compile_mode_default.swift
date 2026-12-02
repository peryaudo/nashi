// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_mode_default(_ r: Recorder) {
    let mode: RunLoop.Mode = RunLoop.Mode.default
    _ = mode
    r.record("compiled", true)
}
