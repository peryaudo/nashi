// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.add(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_add(_ r: Recorder) {
    let f: (NSCountedSet, Any) -> Void = { $0.add($1) }
    _ = f
    r.record("compiled", true)
}
