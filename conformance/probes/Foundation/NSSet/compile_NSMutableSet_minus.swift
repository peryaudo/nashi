// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableSet.minus(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSMutableSet_minus(_ r: Recorder) {
    let f: (NSMutableSet, Set<AnyHashable>) -> Void = { $0.minus($1) }
    _ = f
    r.record("compiled", true)
}
