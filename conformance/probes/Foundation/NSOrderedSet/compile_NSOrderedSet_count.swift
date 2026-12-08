// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_count: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_count(_ r: Recorder) {
    let f: (NSOrderedSet) -> Int = { $0.count }
    _ = f
    r.record("compiled", true)
}
