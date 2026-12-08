// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init_set: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init_set(_ r: Recorder) {
    let f: (Set<AnyHashable>) -> NSOrderedSet = { NSOrderedSet(set: $0) }
    _ = f
    r.record("compiled", true)
}
