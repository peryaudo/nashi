// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.count: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_count(_ r: Recorder) {
    let f: (NSArray) -> Int = { $0.count }
    _ = f
    r.record("compiled", true)
}
