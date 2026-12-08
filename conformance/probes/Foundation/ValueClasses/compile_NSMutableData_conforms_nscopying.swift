// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSMutableData:NSCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSMutableData_conforms_nscopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSMutableData.self))
}
