// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:NSSecureCoding: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_nssecurecoding(_ r: Recorder) {
    func require<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
