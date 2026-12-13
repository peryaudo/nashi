// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_HourCycle(_ r: Recorder) {
    func decodable<T: Decodable>(_ type: T.Type) -> Bool { true }
    func encodable<T: Encodable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func rawrepresentable<T: RawRepresentable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [decodable(Locale.HourCycle.self), encodable(Locale.HourCycle.self), equatable(Locale.HourCycle.self), hashable(Locale.HourCycle.self), rawrepresentable(Locale.HourCycle.self), sendable(Locale.HourCycle.self)])
}
