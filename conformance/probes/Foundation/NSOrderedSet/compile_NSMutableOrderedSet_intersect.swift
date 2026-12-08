// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_intersect: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_intersect(_ r: Recorder) {
    let f: (NSMutableOrderedSet, NSOrderedSet) -> Void = { $0.intersect($1) }
    _ = f
    r.record("compiled", true)
}
