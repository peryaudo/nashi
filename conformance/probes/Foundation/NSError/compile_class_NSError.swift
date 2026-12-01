// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NSError_compile_class_NSError(_ r: Recorder) {
    let type: NSObject.Type = NSError.self
    _ = type
    r.record("compiled", true)
}
