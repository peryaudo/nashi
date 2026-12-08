// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_isEqual_to: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_isEqual_to(_ r: Recorder) {
    let f: (NSOrderedSet, NSOrderedSet) -> Bool = { $0.isEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
