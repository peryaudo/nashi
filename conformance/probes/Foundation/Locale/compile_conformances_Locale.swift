// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_Locale(_ r: Recorder) {
    func customdebugstringconvertible<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    func customreflectable<T: CustomReflectable>(_ type: T.Type) -> Bool { true }
    func customstringconvertible<T: CustomStringConvertible>(_ type: T.Type) -> Bool { true }
    func decodable<T: Decodable>(_ type: T.Type) -> Bool { true }
    func encodable<T: Encodable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func referenceconvertible<T: ReferenceConvertible>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [customdebugstringconvertible(Locale.self), customreflectable(Locale.self), customstringconvertible(Locale.self), decodable(Locale.self), encodable(Locale.self), equatable(Locale.self), hashable(Locale.self), referenceconvertible(Locale.self), sendable(Locale.self)])
}
