// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerationOptions.concurrent: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerationOptions_concurrent(_ r: Recorder) {
    let f: NSEnumerationOptions = NSEnumerationOptions.concurrent
    _ = f
    r.record("compiled", true)
}
