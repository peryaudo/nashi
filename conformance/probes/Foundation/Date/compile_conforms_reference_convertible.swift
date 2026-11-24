// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Date_compile_conforms_reference_convertible(_ r: Recorder) {
    func require<T: ReferenceConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Date.self))
    r.record("referenceTypeIsNSDate", Date.ReferenceType.self == NSDate.self)
}
