// SPDX-License-Identifier: Apache-2.0
// the synthesized objectWillChange emits nothing on subscription and once for a set of a published property.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_emits_on_published_set(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    r.record("after subscribe", count)
    model.number = 2
    r.record("after set", count)
    withExtendedLifetime(cancellable) {}
}
