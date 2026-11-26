// SPDX-License-Identifier: Apache-2.0
// Compile probe: a Publisher that cannot fail has sink(receiveValue:), which returns an AnyCancellable.
import Combine
import ProbeKit

func probe_Combine_Sink_compile_Publisher_sink_value(_ r: Recorder) {
    func attach<P: Publisher>(_ publisher: P, _ value: @escaping (P.Output) -> Void) -> AnyCancellable where P.Failure == Never {
        publisher.sink(receiveValue: value)
    }
    r.record("compiles", true)
}
