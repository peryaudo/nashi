// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_class_NSMutableArray(_ r: Recorder) {
    let f: NSMutableArray.Type = NSMutableArray.self
    _ = f
    r.record("compiled", true)
}
