// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableIndexSet.remove(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSMutableIndexSet_remove_2(_ r: Recorder) {
    let f: (NSMutableIndexSet, IndexSet) -> Void = { $0.remove($1) }
    _ = f
    r.record("compiled", true)
}
