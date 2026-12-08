// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.indexes(passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_indexes_passingTest(_ r: Recorder) {
    let f: (NSIndexSet) -> IndexSet = { $0.indexes(passingTest: { _, _ in true }) }
    _ = f
    r.record("compiled", true)
}
