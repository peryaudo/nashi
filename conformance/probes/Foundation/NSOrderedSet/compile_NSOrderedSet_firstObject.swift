// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_firstObject: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_firstObject(_ r: Recorder) {
    let f: (NSOrderedSet) -> Any? = { $0.firstObject }
    _ = f
    r.record("compiled", true)
}
