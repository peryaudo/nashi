// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_class_RunLoop(_ r: Recorder) {
    let type: NSObject.Type = RunLoop.self
    _ = type
    r.record("compiled", true)
}
