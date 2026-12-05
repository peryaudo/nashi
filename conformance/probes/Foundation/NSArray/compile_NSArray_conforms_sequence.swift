// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSArray:Sequence: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_NSArray_compile_NSArray_conforms_sequence(_ r: Recorder) {
    func require<T: Sequence>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSArray.self))
}
