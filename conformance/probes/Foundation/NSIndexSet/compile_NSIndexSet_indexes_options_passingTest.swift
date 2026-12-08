// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.indexes(options:passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_indexes_options_passingTest(_ r: Recorder) {
    let f: (NSIndexSet) -> IndexSet = { $0.indexes(options: [], passingTest: { _, _ in true }) }
    _ = f
    r.record("compiled", true)
}
