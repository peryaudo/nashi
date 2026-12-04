// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator(_ r: Recorder) {
    let t: NSObject.Type = NSEnumerator.self
    let value: NSEnumerator = NSDictionary().keyEnumerator()
    _ = (t, value)
    r.record("compiled", true)
}
