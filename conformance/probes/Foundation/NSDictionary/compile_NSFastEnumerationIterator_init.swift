// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFastEnumerationIterator.init(_:): the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSFastEnumerationIterator_init(_ r: Recorder) {
    let f: (any NSFastEnumeration) -> NSFastEnumerationIterator = NSFastEnumerationIterator.init(_:)
    _ = f
    r.record("compiled", true)
}
