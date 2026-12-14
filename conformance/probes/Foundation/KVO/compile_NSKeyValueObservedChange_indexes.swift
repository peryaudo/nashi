// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange.indexes: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservedChange_indexes(_ r: Recorder) {
    let f: (NSKeyValueObservedChange<Int>) -> IndexSet? = { $0.indexes }
    _ = f
    r.record("compiled", true)
}
