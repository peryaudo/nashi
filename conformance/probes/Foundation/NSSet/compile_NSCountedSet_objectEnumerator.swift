// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.objectEnumerator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_objectEnumerator(_ r: Recorder) {
    let f: (NSCountedSet) -> NSEnumerator = { $0.objectEnumerator() }
    _ = f
    r.record("compiled", true)
}
