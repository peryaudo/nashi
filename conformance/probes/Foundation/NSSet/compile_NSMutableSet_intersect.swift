// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.intersect(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_intersect(_ r: Recorder) {
    let f: (NSMutableSet, Set<AnyHashable>) -> Void = { $0.intersect($1) }
    _ = f
    r.record("compiled", true)
}
