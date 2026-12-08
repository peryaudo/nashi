// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_objectEnumerator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_objectEnumerator(_ r: Recorder) {
    let f: (NSOrderedSet) -> NSEnumerator = { $0.objectEnumerator() }
    _ = f
    r.record("compiled", true)
}
