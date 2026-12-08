// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init(_ r: Recorder) {
    let f: () -> NSOrderedSet = { NSOrderedSet() }
    _ = f
    r.record("compiled", true)
}
