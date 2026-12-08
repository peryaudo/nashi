// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_addObjects_from: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_addObjects_from(_ r: Recorder) {
    let f: (NSMutableOrderedSet, [Any]) -> Void = { $0.addObjects(from: $1) }
    _ = f
    r.record("compiled", true)
}
