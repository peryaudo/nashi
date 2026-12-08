// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_isSubset_of_2: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_isSubset_of_2(_ r: Recorder) {
    let f: (NSOrderedSet, Set<AnyHashable>) -> Bool = { $0.isSubset(of: $1) }
    _ = f
    r.record("compiled", true)
}
