// SPDX-License-Identifier: Apache-2.0
// Compile probe of NSDate:NSCopying: the declaration api-docs records.
import Foundation
import ProbeKit

func probe_Foundation_ValueClasses_compile_NSDate_conforms_nscopying(_ r: Recorder) {
    func require<T: NSCopying>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(NSDate.self))
}
