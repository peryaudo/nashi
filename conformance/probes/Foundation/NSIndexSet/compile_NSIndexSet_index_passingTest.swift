// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.index(passingTest:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_index_passingTest(_ r: Recorder) {
    let f: (NSIndexSet) -> Int = { $0.index(passingTest: { _, _ in true }) }
    _ = f
    r.record("compiled", true)
}
