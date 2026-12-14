// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.init(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_init(_ r: Recorder) {
    let f: () -> NSMutableArray = { NSMutableArray() }
    _ = f
    r.record("compiled", true)
}
