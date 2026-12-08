// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.intersects(in:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_intersects_in(_ r: Recorder) {
    let f: (NSIndexSet, NSRange) -> Bool = { $0.intersects(in: $1) }
    _ = f
    r.record("compiled", true)
}
