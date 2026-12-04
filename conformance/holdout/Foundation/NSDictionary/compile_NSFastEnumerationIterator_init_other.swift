// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFastEnumerationIterator.init(_:), in another form than the public probe compile_NSFastEnumerationIterator_init.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSFastEnumerationIterator_init_other(_ r: Recorder) {
    let iterator: NSFastEnumerationIterator = NSFastEnumerationIterator(NSDictionary())
    _ = iterator
    r.record("compiled", true)
}
