// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_intersects: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_intersects(_ r: Recorder) {
    let f: (NSOrderedSet, NSOrderedSet) -> Bool = { $0.intersects($1) }
    _ = f
    r.record("compiled", true)
}
