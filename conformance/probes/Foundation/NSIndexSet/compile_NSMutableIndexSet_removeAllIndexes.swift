// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet.removeAllIndexes(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_removeAllIndexes(_ r: Recorder) {
    let f: (NSMutableIndexSet) -> Void = { $0.removeAllIndexes() }
    _ = f
    r.record("compiled", true)
}
