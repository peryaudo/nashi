// SPDX-License-Identifier: Apache-2.0
import Foundation
import ProbeKit

func probe_Foundation_Locale_compile_conformances_Variant(_ r: Recorder) {
    func customdebugstringconvertible<T: CustomDebugStringConvertible>(_ type: T.Type) -> Bool { true }
    func decodable<T: Decodable>(_ type: T.Type) -> Bool { true }
    func encodable<T: Encodable>(_ type: T.Type) -> Bool { true }
    func equatable<T: Equatable>(_ type: T.Type) -> Bool { true }
    func expressiblebyextendedgraphemeclusterliteral<T: ExpressibleByExtendedGraphemeClusterLiteral>(_ type: T.Type) -> Bool { true }
    func expressiblebystringliteral<T: ExpressibleByStringLiteral>(_ type: T.Type) -> Bool { true }
    func expressiblebyunicodescalarliteral<T: ExpressibleByUnicodeScalarLiteral>(_ type: T.Type) -> Bool { true }
    func hashable<T: Hashable>(_ type: T.Type) -> Bool { true }
    func sendable<T: Sendable>(_ type: T.Type) -> Bool { true }
    r.record("conforms", [customdebugstringconvertible(Locale.Variant.self), decodable(Locale.Variant.self), encodable(Locale.Variant.self), equatable(Locale.Variant.self), expressiblebyextendedgraphemeclusterliteral(Locale.Variant.self), expressiblebystringliteral(Locale.Variant.self), expressiblebyunicodescalarliteral(Locale.Variant.self), hashable(Locale.Variant.self), sendable(Locale.Variant.self)])
}
