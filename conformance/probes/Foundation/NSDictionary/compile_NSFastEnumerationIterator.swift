// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFastEnumerationIterator: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSFastEnumerationIterator(_ r: Recorder) {
    let t: NSFastEnumerationIterator.Type = NSFastEnumerationIterator.self
    let value: NSFastEnumerationIterator = NSDictionary().keyEnumerator().makeIterator()
    _ = (t, value)
    r.record("compiled", true)
}
