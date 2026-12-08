// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet.shiftIndexesStarting(at:by:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_shiftIndexesStarting_at_by(_ r: Recorder) {
    let f: (NSMutableIndexSet, Int, Int) -> Void = { $0.shiftIndexesStarting(at: $1, by: $2) }
    _ = f
    r.record("compiled", true)
}
