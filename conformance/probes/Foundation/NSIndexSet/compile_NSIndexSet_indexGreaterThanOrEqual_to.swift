// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.indexGreaterThanOrEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_indexGreaterThanOrEqual_to(_ r: Recorder) {
    let f: (NSIndexSet, Int) -> Int = { $0.indexGreaterThanOrEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
