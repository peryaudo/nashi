// SPDX-License-Identifier: Apache-2.0
// Compile probe: Subscribers.Assign is a Subscriber of its input that cannot fail, a Cancellable, and has a text, a mirror, and a playground description.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_conformances_Assign(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    func need<T: Subscriber & Cancellable & CustomCombineIdentifierConvertible & CustomStringConvertible & CustomReflectable & CustomPlaygroundDisplayConvertible>(_: T.Type) where T.Input == Int, T.Failure == Never {}
    need(Assign.self)
    func same<T>(_: T.Type, _: T.Type) {}
    same(Assign.Failure.self, Never.self)
    r.record("compiles", true)
}
