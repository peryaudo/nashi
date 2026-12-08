// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_intersectsSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_intersectsSet(_ r: Recorder) {
    let f: (NSOrderedSet, Set<AnyHashable>) -> Bool = { $0.intersectsSet($1) }
    _ = f
    r.record("compiled", true)
}
