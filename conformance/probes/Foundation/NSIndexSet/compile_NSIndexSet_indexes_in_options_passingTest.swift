// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.indexes(in:options:passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_indexes_in_options_passingTest(_ r: Recorder) {
    let f: (NSIndexSet, NSRange) -> IndexSet = { $0.indexes(in: $1, options: [], passingTest: { _, _ in true }) }
    _ = f
    r.record("compiled", true)
}
