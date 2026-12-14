// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange.kind: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservedChange_kind(_ r: Recorder) {
    let f: (NSKeyValueObservedChange<Int>) -> NSKeyValueObservedChange<Int>.Kind = { $0.kind }
    _ = f
    r.record("compiled", true)
}
