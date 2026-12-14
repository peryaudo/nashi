// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions.new: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingOptions_new(_ r: Recorder) {
    let f: NSKeyValueObservingOptions = NSKeyValueObservingOptions.new
    _ = f
    r.record("compiled", true)
}
