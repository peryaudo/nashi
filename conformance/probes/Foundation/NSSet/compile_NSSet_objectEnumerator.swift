// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.objectEnumerator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_objectEnumerator(_ r: Recorder) {
    let f: (NSSet) -> NSEnumerator = { $0.objectEnumerator() }
    _ = f
    r.record("compiled", true)
}
