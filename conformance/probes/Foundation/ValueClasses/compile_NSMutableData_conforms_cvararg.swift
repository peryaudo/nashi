// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:CVarArg: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
