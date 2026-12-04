// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerationOptions.reverse: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerationOptions_reverse(_ r: Recorder) {
    let f: NSEnumerationOptions = NSEnumerationOptions.reverse
    _ = f
    r.record("compiled", true)
}
