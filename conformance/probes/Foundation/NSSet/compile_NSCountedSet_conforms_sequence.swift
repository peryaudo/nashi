// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSCountedSet:Sequence: the conformance api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSSet_compile_NSCountedSet_conforms_sequence(_ r: Recorder) {
    func require<T: Sequence>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSCountedSet.self))
}
