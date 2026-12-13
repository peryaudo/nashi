// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_LanguageCode_IdentifierType(_ r: Recorder) {
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [equatable(Locale.LanguageCode.IdentifierType.self), hashable(Locale.LanguageCode.IdentifierType.self), sendable(Locale.LanguageCode.IdentifierType.self)])
}
