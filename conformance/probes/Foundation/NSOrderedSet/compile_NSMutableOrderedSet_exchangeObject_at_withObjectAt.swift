// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_exchangeObject_at_withObjectAt: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_exchangeObject_at_withObjectAt(_ r: Recorder) {
    let f: (NSMutableOrderedSet, Int, Int) -> Void = { $0.exchangeObject(at: $1, withObjectAt: $2) }
    _ = f
    r.record("compiled", true)
}
