// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange.isPrior: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservedChange_isPrior(_ r: Recorder) {
    let f: (NSKeyValueObservedChange<Int>) -> Bool = { $0.isPrior }
    _ = f
    r.record("compiled", true)
}
