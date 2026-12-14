// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.removeLastObject(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_removeLastObject(_ r: Recorder) {
    let f: (NSMutableArray) -> Void = { $0.removeLastObject() }
    _ = f
    r.record("compiled", true)
}
