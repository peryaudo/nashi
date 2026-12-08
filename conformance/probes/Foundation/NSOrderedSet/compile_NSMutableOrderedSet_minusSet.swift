// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_minusSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_minusSet(_ r: Recorder) {
    let f: (NSMutableOrderedSet, Set<AnyHashable>) -> Void = { $0.minusSet($1) }
    _ = f
    r.record("compiled", true)
}
