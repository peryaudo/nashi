// SPDX-License-Identifier: Apache-2.0
// sets made before objectWillChange was first read are not emitted to a later subscriber, and later sets are.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_set_before_first_access(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    model.number = 2
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    r.record("after subscribe", count)
    model.number = 3
    r.record("after set", count)
    withExtendedLifetime(cancellable) {}
}
