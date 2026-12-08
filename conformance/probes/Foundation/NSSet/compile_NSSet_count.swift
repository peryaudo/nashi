// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.count: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_count(_ r: Recorder) {
    let f: (NSSet) -> Int = { $0.count }
    _ = f
    r.record("compiled", true)
}
