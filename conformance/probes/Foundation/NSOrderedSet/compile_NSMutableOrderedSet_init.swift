// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableOrderedSet_init: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSMutableOrderedSet_init(_ r: Recorder) {
    let f: () -> NSMutableOrderedSet = { NSMutableOrderedSet() }
    _ = f
    r.record("compiled", true)
}
