// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_mode_init(_ r: Recorder) {
    let f: (String) -> RunLoop.Mode = RunLoop.Mode.init(_:)
    _ = f
    r.record("compiled", true)
}
