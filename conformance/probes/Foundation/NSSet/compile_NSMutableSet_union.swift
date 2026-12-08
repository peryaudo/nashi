// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.union(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_union(_ r: Recorder) {
    let f: (NSMutableSet, Set<AnyHashable>) -> Void = { $0.union($1) }
    _ = f
    r.record("compiled", true)
}
