// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.contains(in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_contains_in(_ r: Recorder) {
    let f: (NSIndexSet, NSRange) -> Bool = { $0.contains(in: $1) }
    _ = f
    r.record("compiled", true)
}
