// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSet.init(indexSet:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSet_init_indexSet(_ r: Recorder) {
    _ = NSIndexSet(indexSet: IndexSet([1]))
    r.record("compiled", true)
}
