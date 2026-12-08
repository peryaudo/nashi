// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_set: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_set(_ r: Recorder) {
    let f: (NSOrderedSet) -> Set<AnyHashable> = { $0.set }
    _ = f
    r.record("compiled", true)
}
