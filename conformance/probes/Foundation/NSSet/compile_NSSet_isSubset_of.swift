// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.isSubset(of:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_isSubset_of(_ r: Recorder) {
    let f: (NSSet, Set<AnyHashable>) -> Bool = { $0.isSubset(of: $1) }
    _ = f
    r.record("compiled", true)
}
