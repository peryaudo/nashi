// SPDX-License-Identifier: Apache-2.0
// Compile probe: the property receiveCompletion is a closure of the completion.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Sink_receiveCompletion(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let read: (Subscribers.Sink<Int, Failed>) -> (Subscribers.Completion<Failed>) -> Void = { $0.receiveCompletion }
    _ = read
    r.record("compiles", true)
}
