// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_subscript: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_subscript(_ r: Recorder) {
    let f: (NSOrderedSet, Int) -> Any = { $0[$1] }
    _ = f
    r.record("compiled", true)
}
