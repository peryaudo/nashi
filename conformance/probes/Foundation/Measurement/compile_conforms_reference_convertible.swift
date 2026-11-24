// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_conforms_reference_convertible(_ r: Recorder) {
    func require<T: ReferenceConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Measurement<UnitLength>.self))
    r.record("referenceTypeIsNSMeasurement", Measurement<UnitLength>.ReferenceType.self == NSMeasurement.self)
}
