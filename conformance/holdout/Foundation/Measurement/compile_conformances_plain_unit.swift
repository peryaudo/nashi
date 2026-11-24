// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Measurement_compile_conformances_plain_unit(_ r: Recorder) {
    func require<T: Comparable & Hashable & Codable & Sendable & CustomStringConvertible & CustomDebugStringConvertible & CustomReflectable & ReferenceConvertible>(_ type: T.Type) -> Bool { true }
    r.record("conforms", require(Measurement<Unit>.self))
}
