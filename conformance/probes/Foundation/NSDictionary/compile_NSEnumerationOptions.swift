// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerationOptions: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerationOptions(_ r: Recorder) {
    let t: NSEnumerationOptions.Type = NSEnumerationOptions.self
    let value: NSEnumerationOptions = []
    _ = (t, value)
    r.record("compiled", true)
}
