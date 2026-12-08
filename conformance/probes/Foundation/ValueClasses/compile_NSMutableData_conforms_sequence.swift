// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:Sequence: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_sequence(_ r: Recorder) {
    func require<T: Sequence>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
