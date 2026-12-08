// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.countOfIndexes(in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_countOfIndexes_in(_ r: Recorder) {
    let f: (NSIndexSet, NSRange) -> Int = { $0.countOfIndexes(in: $1) }
    _ = f
    r.record("compiled", true)
}
