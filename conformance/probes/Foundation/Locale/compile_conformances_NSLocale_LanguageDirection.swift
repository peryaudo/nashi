// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_NSLocale_LanguageDirection(_ r: Recorder) {
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func rawrepresentable<T: RawRepresentable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [equatable(NSLocale.LanguageDirection.self), hashable(NSLocale.LanguageDirection.self), rawrepresentable(NSLocale.LanguageDirection.self), sendable(NSLocale.LanguageDirection.self)])
}
