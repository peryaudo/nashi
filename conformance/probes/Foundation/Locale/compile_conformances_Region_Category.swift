// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_Region_Category(_ r: Recorder) {
    func customdebugstringconvertible<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    func decodable<T: Decodable>(_ type: T.Type) -> Bool { true }
    func encodable<T: Encodable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [customdebugstringconvertible(Locale.Region.Category.self), decodable(Locale.Region.Category.self), encodable(Locale.Region.Category.self), equatable(Locale.Region.Category.self), hashable(Locale.Region.Category.self), sendable(Locale.Region.Category.self)])
}
