// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSOrderedSet_array: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSOrderedSet_compile_NSOrderedSet_array(_ r: Recorder) {
    let f: (NSOrderedSet) -> [Any] = { $0.array }
    _ = f
    r.record("compiled", true)
}
