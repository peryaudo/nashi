// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_RunLoop_compile_class_Port(_ r: Recorder) {
    let type: NSObject.Type = Port.self
    _ = type
    r.record("compiled", true)
}
