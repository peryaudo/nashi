// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_union: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_union(_ r: Recorder) {
    let f: (NSMutableOrderedSet, NSOrderedSet) -> Void = { $0.union($1) }
    _ = f
    r.record("compiled", true)
}
