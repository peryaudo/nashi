// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init_orderedSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init_orderedSet(_ r: Recorder) {
    let f: (NSOrderedSet) -> NSOrderedSet = { NSOrderedSet(orderedSet: $0) }
    _ = f
    r.record("compiled", true)
}
