// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Threading_compile_class_NSLock(_ r: Recorder) {
    let type: NSObject.Type = NSLock.self
    _ = type
    r.record("compiled", true)
}
