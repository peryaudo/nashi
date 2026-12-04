// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSFastEnumerationIterator:IteratorProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSFastEnumerationIterator_conforms_iteratorprotocol(_ r: Recorder) {
    func require<T: IteratorProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSFastEnumerationIterator.self))
}
