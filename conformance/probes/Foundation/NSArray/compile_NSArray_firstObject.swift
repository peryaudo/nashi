// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.firstObject: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_firstObject(_ r: Recorder) {
    let f: (NSArray) -> Any? = { $0.firstObject }
    _ = f
    r.record("compiled", true)
}
