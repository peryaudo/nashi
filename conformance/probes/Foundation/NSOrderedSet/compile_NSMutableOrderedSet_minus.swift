// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_minus: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_minus(_ r: Recorder) {
    let f: (NSMutableOrderedSet, NSOrderedSet) -> Void = { $0.minus($1) }
    _ = f
    r.record("compiled", true)
}
