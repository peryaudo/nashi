// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSObject: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSObject_compile_class_NSObject(_ r: Recorder) {
    let t: NSObject.Type = NSObject.self
    _ = t
    r.record("compiled", true)
}
