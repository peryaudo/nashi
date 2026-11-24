// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_conformances_RoundingMode(_ r: Recorder) {
    func bitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func rawRepresentable<T: RawRepresentable>(_ type: T.Type) -> Bool where T.RawValue == UInt { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    func sendableMetatype<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [bitwiseCopyable(NumberFormatter.RoundingMode.self), equatable(NumberFormatter.RoundingMode.self), hashable(NumberFormatter.RoundingMode.self), rawRepresentable(NumberFormatter.RoundingMode.self), sendable(NumberFormatter.RoundingMode.self), sendableMetatype(NumberFormatter.RoundingMode.self)])
}
