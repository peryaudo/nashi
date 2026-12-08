// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.init(set:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_init_set(_ r: Recorder) {
    let f: (Set<AnyHashable>) -> NSCountedSet = { NSCountedSet(set: $0) }
    _ = f
    r.record("compiled", true)
}
