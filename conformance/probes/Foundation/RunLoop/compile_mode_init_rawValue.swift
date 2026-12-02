// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_mode_init_rawValue(_ r: Recorder) {
    let f: (String) -> RunLoop.Mode = RunLoop.Mode.init(rawValue:)
    _ = f
    r.record("compiled", true)
}
