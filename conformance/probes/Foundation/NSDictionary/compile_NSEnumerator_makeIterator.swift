// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator.makeIterator(): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator_makeIterator(_ r: Recorder) {
    let f: (NSEnumerator) -> () -> NSFastEnumerationIterator = NSEnumerator.makeIterator
    _ = f
    r.record("compiled", true)
}
