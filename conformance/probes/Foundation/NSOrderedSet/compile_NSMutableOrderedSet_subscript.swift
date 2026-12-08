// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_subscript: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_subscript(_ r: Recorder) {
    let g: (NSMutableOrderedSet, Int) -> Any = { $0[$1] }
    let s: (NSMutableOrderedSet, Int, Any) -> Void = { $0[$1] = $2 }
    _ = (g, s)
    r.record("compiled", true)
}
