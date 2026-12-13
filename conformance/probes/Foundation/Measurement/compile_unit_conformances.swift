// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_unit_conformances(_ r: Recorder) {
    func copying<T: NSCopying>(_ type: T.Type) -> Bool { true }
    func secureCoding<T: NSSecureCoding>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("copying", copying(Unit.self))
    r.record("secureCoding", secureCoding(Unit.self))
    r.record("sendable", sendable(Unit.self))
}
