// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSSet.contains(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSSet_contains(_ r: Recorder) {
    let f: (NSSet, Any) -> Bool = { $0.contains($1) }
    _ = f
    r.record("compiled", true)
}
