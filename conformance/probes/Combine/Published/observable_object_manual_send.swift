// SPDX-License-Identifier: Apache-2.0
// a send() on the synthesized objectWillChange of an object with a published property reaches its subscriber.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_manual_send(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.objectWillChange.send()
    r.record("after send", count)
    model.number = 2
    r.record("after set", count)
    withExtendedLifetime(cancellable) {}
}
