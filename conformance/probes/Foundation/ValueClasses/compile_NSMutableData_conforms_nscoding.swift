// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:NSCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_nscoding(_ r: Recorder) {
    func require<T: NSCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
