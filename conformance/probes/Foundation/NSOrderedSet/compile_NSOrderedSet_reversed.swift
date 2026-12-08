// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_reversed: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_reversed(_ r: Recorder) {
    let f: (NSOrderedSet) -> NSOrderedSet = { $0.reversed }
    _ = f
    r.record("compiled", true)
}
