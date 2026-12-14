// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions.old: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingOptions_old(_ r: Recorder) {
    let f: NSKeyValueObservingOptions = NSKeyValueObservingOptions.old
    _ = f
    r.record("compiled", true)
}
