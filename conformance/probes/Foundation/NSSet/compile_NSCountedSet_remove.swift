// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet.remove(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_remove(_ r: Recorder) {
    let f: (NSCountedSet, Any) -> Void = { $0.remove($1) }
    _ = f
    r.record("compiled", true)
}
