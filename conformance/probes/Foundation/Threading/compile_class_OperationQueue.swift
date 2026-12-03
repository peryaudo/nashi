// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_class_OperationQueue(_ r: Recorder) {
    let type: NSObject.Type = OperationQueue.self
    _ = type
    r.record("compiled", true)
}
