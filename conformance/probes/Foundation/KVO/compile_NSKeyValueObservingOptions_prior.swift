// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSKeyValueObservingOptions.prior: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_KVO_compile_NSKeyValueObservingOptions_prior(_ r: Recorder) {
    let f: NSKeyValueObservingOptions = NSKeyValueObservingOptions.prior
    _ = f
    r.record("compiled", true)
}
