// SPDX-License-Identifier: Apache-2.0
// Compile probe: the protocols AnySubscriber conforms to.
import Combine
import ProbeKit

func probe_Combine_Protocols_compile_conformances_AnySubscriber(_ r: Recorder) {
    func need<T: Subscriber & CustomStringConvertible & CustomReflectable & CustomPlaygroundDisplayConvertible & CustomCombineIdentifierConvertible>(_: T.Type) where T.Input == Int, T.Failure == Never {}
    need(AnySubscriber<Int, Never>.self)
    r.record("compiles", true)
}
