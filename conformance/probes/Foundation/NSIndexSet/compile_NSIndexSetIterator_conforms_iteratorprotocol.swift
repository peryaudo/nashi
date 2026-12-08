// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSIndexSetIterator:IteratorProtocol: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSIndexSet_compile_NSIndexSetIterator_conforms_iteratorprotocol(_ r: Recorder) {
    func require<T: IteratorProtocol>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSIndexSetIterator.self))
}
