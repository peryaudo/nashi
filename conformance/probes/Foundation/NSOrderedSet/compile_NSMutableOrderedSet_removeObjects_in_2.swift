// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_removeObjects_in_2: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_removeObjects_in_2(_ r: Recorder) {
    let f: (NSMutableOrderedSet, NSRange) -> Void = { $0.removeObjects(in: $1) }
    _ = f
    r.record("compiled", true)
}
