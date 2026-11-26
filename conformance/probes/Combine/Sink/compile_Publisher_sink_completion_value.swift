// SPDX-License-Identifier: Apache-2.0
// Compile probe: every Publisher has sink(receiveCompletion:receiveValue:), which returns an AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Publisher_sink_completion_value(_ r: Recorder) {
    func attach<P: Publisher>(_ publisher: P, _ completion: @escaping (Subscribers.Completion<P.Failure>) -> Void, _ value: @escaping (P.Output) -> Void) -> AnyCancellable {
        publisher.sink(receiveCompletion: completion, receiveValue: value)
    }
    r.record("compiles", true)
}
