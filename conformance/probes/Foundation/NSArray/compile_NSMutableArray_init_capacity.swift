// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableArray.init(capacity:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSMutableArray_init_capacity(_ r: Recorder) {
    let f: (Int) -> NSMutableArray = { NSMutableArray(capacity: $0) }
    _ = f
    r.record("compiled", true)
}
