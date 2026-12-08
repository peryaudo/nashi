// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.addingObjects(from:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_addingObjects_from(_ r: Recorder) {
    let f: (NSSet, Set<AnyHashable>) -> Set<AnyHashable> = { $0.addingObjects(from: $1) }
    _ = f
    r.record("compiled", true)
}
