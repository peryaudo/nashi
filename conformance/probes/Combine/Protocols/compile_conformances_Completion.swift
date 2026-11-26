// SPDX-License-Identifier: Apache-2.0
// Compile probe: Subscribers.Completion is Equatable, Hashable, Encodable, Decodable, and Sendable when its Failure is.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_conformances_Completion(_ r: Recorder) {
    struct Rich: Error, Hashable, Codable {}
    func need<T: Equatable & Hashable & Encodable & Decodable & Sendable>(_: T.Type) {}
    need(Subscribers.Completion<Rich>.self)
    let equal: (Subscribers.Completion<Rich>, Subscribers.Completion<Rich>) -> Bool = (==)
    let hash: (Subscribers.Completion<Rich>, inout Hasher) -> Void = { $0.hash(into: &$1) }
    let encode: (Subscribers.Completion<Rich>) -> (any Encoder) throws -> Void = Subscribers.Completion<Rich>.encode(to:)
    let decode: (any Decoder) throws -> Subscribers.Completion<Rich> = Subscribers.Completion<Rich>.init(from:)
    _ = (equal, hash, encode, decode)
    r.record("compiles", true)
}
