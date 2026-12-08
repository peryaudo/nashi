// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate:CVarArg: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_conforms_cvararg(_ r: Recorder) {
    func require<T: CVarArg>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSDate.self))
}
