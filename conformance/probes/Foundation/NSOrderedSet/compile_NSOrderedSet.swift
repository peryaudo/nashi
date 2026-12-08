// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet(_ r: Recorder) {
    let f: () -> NSOrderedSet = { NSOrderedSet() }
    _ = f
    r.record("compiled", true)
}
