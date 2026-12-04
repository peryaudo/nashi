// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFastEnumerationIterator.next(), the requirement of IteratorProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSFastEnumerationIterator_next(_ r: Recorder) {
    let f: (inout NSFastEnumerationIterator) -> Any? = { $0.next() }
    _ = f
    r.record("compiled", true)
}
