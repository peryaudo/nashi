// SPDX-License-Identifier: Apache-2.0
// Compile probe: the final class Subscribers.Sink, generic over its input and an error.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_type_Sink(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    func need<T: AnyObject>(_: T.Type) {}
    need(Subscribers.Sink<Int, Never>.self)
    need(Subscribers.Sink<String, Failed>.self)
    r.record("compiles", true)
}
