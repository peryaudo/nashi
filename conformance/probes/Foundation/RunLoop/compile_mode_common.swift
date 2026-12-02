// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_mode_common(_ r: Recorder) {
    let mode: RunLoop.Mode = RunLoop.Mode.common
    _ = mode
    r.record("compiled", true)
}
