// SPDX-License-Identifier: Apache-2.0
// after the subscription to objectWillChange is cancelled a set emits nothing to it, and the property still changes.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_cancel_stops(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.number = 2
    cancellable.cancel()
    model.number = 3
    r.record("count", count)
    r.record("property", model.number)
}
