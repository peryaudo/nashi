// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols CombineIdentifier conforms to, with the members they require.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_conformances_CombineIdentifier(_ r: Recorder) {
    func need<T: Hashable & CustomStringConvertible>(_: T.Type) {}
    need(CombineIdentifier.self)
    let equal: (CombineIdentifier, CombineIdentifier) -> Bool = (==)
    let hash: (CombineIdentifier, inout Hasher) -> Void = { $0.hash(into: &$1) }
    _ = (equal, hash)
    r.record("compiles", true)
}
