// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange.newValue: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservedChange_newValue(_ r: Recorder) {
    let f: (NSKeyValueObservedChange<Int>) -> Int? = { $0.newValue }
    _ = f
    r.record("compiled", true)
}
