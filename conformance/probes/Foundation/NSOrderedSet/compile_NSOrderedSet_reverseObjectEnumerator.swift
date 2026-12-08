// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_reverseObjectEnumerator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_reverseObjectEnumerator(_ r: Recorder) {
    let f: (NSOrderedSet) -> NSEnumerator = { $0.reverseObjectEnumerator() }
    _ = f
    r.record("compiled", true)
}
