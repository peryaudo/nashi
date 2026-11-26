// SPDX-License-Identifier: Apache-2.0
// Compile probe: init(receiveCompletion:receiveValue:) takes two escaping closures.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Sink_init(_ r: Recorder) {
    struct Failed: Error, Equatable {
        var code: Int
    }
    let make: (@escaping (Subscribers.Completion<Failed>) -> Void, @escaping (Int) -> Void) -> Subscribers.Sink<Int, Failed>
        = Subscribers.Sink<Int, Failed>.init(receiveCompletion:receiveValue:)
    _ = make
    r.record("compiles", true)
}
