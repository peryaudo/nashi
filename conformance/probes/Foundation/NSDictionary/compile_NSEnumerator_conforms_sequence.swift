// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSEnumerator:Sequence: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSDictionary_compile_NSEnumerator_conforms_sequence(_ r: Recorder) {
    func require<T: Sequence>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSEnumerator.self))
}
