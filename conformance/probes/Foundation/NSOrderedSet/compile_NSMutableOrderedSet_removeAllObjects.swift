// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_removeAllObjects: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_removeAllObjects(_ r: Recorder) {
    let f: (NSMutableOrderedSet) -> Void = { $0.removeAllObjects() }
    _ = f
    r.record("compiled", true)
}
