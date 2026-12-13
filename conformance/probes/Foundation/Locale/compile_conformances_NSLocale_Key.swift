// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_NSLocale_Key(_ r: Recorder) {
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func rawrepresentable<T: RawRepresentable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [equatable(NSLocale.Key.self), hashable(NSLocale.Key.self), rawrepresentable(NSLocale.Key.self), sendable(NSLocale.Key.self)])
}
