// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols Subscribers.Demand conforms to, with the members they require.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_conformances_Demand(_ r: Recorder) {
    func need<T: Comparable & Hashable & Codable & Sendable & CustomStringConvertible>(_: T.Type) {}
    need(Subscribers.Demand.self)
    let description: (Subscribers.Demand) -> String = { $0.description }
    let hash: (Subscribers.Demand, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = (description, hash)
    r.record("compiles", true)
}
