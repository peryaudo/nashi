// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_intersectSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_intersectSet(_ r: Recorder) {
    let f: (NSMutableOrderedSet, Set<AnyHashable>) -> Void = { $0.intersectSet($1) }
    _ = f
    r.record("compiled", true)
}
