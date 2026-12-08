// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_init_objects: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_init_objects(_ r: Recorder) {
    let f: (Any, Any) -> NSOrderedSet = { NSOrderedSet(objects: $0, $1) }
    _ = f
    r.record("compiled", true)
}
