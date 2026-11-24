// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_NumberFormatter_compile_conformances_Style(_ r: Recorder) {
    func bitwiseCopyable<T: BitwiseCopyable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func rawRepresentable<T: RawRepresentable>(_ type: T.Type) -> Bool where T.RawValue == UInt { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    func sendableMetatype<T: SendableMetatype>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [bitwiseCopyable(NumberFormatter.Style.self), equatable(NumberFormatter.Style.self), hashable(NumberFormatter.Style.self), rawRepresentable(NumberFormatter.Style.self), sendable(NumberFormatter.Style.self), sendableMetatype(NumberFormatter.Style.self)])
}
