// SPDX-License-Identifier: Apache-2.0
// Compile probe: the final class Subscribers.Assign, generic over a root and its input.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_type_Assign(_ r: Recorder) {
    final class Box {
        var value = 0
    }
    typealias Assign = Subscribers.Assign<Box, Int>
    func need<T: AnyObject>(_: T.Type) {}
    need(Assign.self)
    r.record("compiles", true)
}
