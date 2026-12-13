// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_nsmeasurement_conformances(_ r: Recorder) {
    func copying<T: NSCopying>(_ type: T.Type) -> Bool { true }
    func secureCoding<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    r.record("copying", copying(NSMeasurement.self))
    r.record("secureCoding", secureCoding(NSMeasurement.self))
}
