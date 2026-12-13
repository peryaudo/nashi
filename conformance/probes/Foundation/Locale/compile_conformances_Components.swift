// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_Components(_ r: Recorder) {
    func decodable<T: Decodable>(_ type: T.Type) -> Bool { true }
    func encodable<T: Encodable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [decodable(Locale.Components.self), encodable(Locale.Components.self), equatable(Locale.Components.self), hashable(Locale.Components.self), sendable(Locale.Components.self)])
}
