// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.firstIndex: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_firstIndex(_ r: Recorder) {
    let f: (NSIndexSet) -> Int = { $0.firstIndex }
    _ = f
    r.record("compiled", true)
}
