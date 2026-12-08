// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_lastObject: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_lastObject(_ r: Recorder) {
    let f: (NSOrderedSet) -> Any? = { $0.lastObject }
    _ = f
    r.record("compiled", true)
}
