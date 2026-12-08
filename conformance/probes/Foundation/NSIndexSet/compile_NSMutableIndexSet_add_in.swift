// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet.add(in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_add_in(_ r: Recorder) {
    let f: (NSMutableIndexSet, NSRange) -> Void = { $0.add(in: $1) }
    _ = f
    r.record("compiled", true)
}
