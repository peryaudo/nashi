// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_Currency(_ r: Recorder) {
    func customdebugstringconvertible<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    func decodable<T: Decodable>(_ type: T.Type) -> Bool { true }
    func encodable<T: Encodable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func expressiblebyextendedgraphemeclusterliteral<T: ExpressibleByExtendedGraphemeClusterLiteral>(_ type: T.Type) -> Bool { true }
    func expressiblebystringliteral<T: ExpressibleByStringLiteral>(_ type: T.Type) -> Bool { true }
    func expressiblebyunicodescalarliteral<T: ExpressibleByUnicodeScalarLiteral>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [customdebugstringconvertible(Locale.Currency.self), decodable(Locale.Currency.self), encodable(Locale.Currency.self), equatable(Locale.Currency.self), expressiblebyextendedgraphemeclusterliteral(Locale.Currency.self), expressiblebystringliteral(Locale.Currency.self), expressiblebyunicodescalarliteral(Locale.Currency.self), hashable(Locale.Currency.self), sendable(Locale.Currency.self)])
}
