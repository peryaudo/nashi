// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_init_capacity: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_init_capacity(_ r: Recorder) {
    let f: (Int) -> NSMutableOrderedSet = { NSMutableOrderedSet(capacity: $0) }
    _ = f
    r.record("compiled", true)
}
