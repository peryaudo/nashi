// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_class_NSArray(_ r: Recorder) {
    let f: NSArray.Type = NSArray.self
    _ = f
    r.record("compiled", true)
}
