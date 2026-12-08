// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.isEqual(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_isEqual_to(_ r: Recorder) {
    let f: (NSIndexSet, IndexSet) -> Bool = { $0.isEqual(to: $1) }
    _ = f
    r.record("compiled", true)
}
