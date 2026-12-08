// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.intersects(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_intersects(_ r: Recorder) {
    let f: (NSSet, Set<AnyHashable>) -> Bool = { $0.intersects($1) }
    _ = f
    r.record("compiled", true)
}
