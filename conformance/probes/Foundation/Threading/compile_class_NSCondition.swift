// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_class_NSCondition(_ r: Recorder) {
    let type: NSObject.Type = NSCondition.self
    _ = type
    r.record("compiled", true)
}
