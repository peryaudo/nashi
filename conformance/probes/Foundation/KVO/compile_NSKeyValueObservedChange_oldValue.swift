// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange.oldValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservedChange_oldValue(_ r: Recorder) {
    let f: (NSKeyValueObservedChange<Int>) -> Int? = { $0.oldValue }
    _ = f
    r.record("compiled", true)
}
