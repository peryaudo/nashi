// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_mode_equal(_ r: Recorder) {
    let f: (RunLoop.Mode, RunLoop.Mode) -> Bool = (==)
    _ = f
    r.record("compiled", true)
}
