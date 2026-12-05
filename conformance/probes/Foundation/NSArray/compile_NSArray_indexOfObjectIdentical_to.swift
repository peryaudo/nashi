// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray.indexOfObjectIdentical(to:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_indexOfObjectIdentical_to(_ r: Recorder) {
    let f: (NSArray, Any) -> Int = { $0.indexOfObjectIdentical(to: $1) }
    _ = f
    r.record("compiled", true)
}
