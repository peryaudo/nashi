// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.contains(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_contains(_ r: Recorder) {
    let f: (NSIndexSet, Int) -> Bool = { $0.contains($1) }
    _ = f
    r.record("compiled", true)
}
