// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.isEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_isEqual_to(_ r: Recorder) {
    let f: (NSSet, Set<AnyHashable>) -> Bool = { $0.isEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
