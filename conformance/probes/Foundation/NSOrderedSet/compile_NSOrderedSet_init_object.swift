// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init_object: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init_object(_ r: Recorder) {
    let f: (Any) -> NSOrderedSet = { NSOrderedSet(object: $0) }
    _ = f
    r.record("compiled", true)
}
