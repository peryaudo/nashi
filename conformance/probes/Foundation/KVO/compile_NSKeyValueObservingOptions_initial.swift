// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions.initial: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingOptions_initial(_ r: Recorder) {
    let f: NSKeyValueObservingOptions = NSKeyValueObservingOptions.initial
    _ = f
    r.record("compiled", true)
}
