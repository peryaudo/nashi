// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.contains(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_contains(_ r: Recorder) {
    let f: (NSArray, Any) -> Bool = { $0.contains($1) }
    _ = f
    r.record("compiled", true)
}
