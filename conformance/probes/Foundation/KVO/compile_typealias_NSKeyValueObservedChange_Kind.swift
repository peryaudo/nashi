// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservedChange.Kind: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_typealias_NSKeyValueObservedChange_Kind(_ r: Recorder) {
    let f: NSKeyValueObservedChange<Int>.Kind = NSKeyValueChange.setting
    _ = f
    r.record("compiled", true)
}
