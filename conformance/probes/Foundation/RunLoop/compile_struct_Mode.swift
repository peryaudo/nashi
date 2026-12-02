// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_struct_Mode(_ r: Recorder) {
    let type: RunLoop.Mode.Type = RunLoop.Mode.self
    _ = type
    r.record("compiled", true)
}
