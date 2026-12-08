// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.count: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_count(_ r: Recorder) {
    let f: (NSIndexSet) -> Int = { $0.count }
    _ = f
    r.record("compiled", true)
}
