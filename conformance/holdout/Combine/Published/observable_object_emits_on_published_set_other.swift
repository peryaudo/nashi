// SPDX-License-Identifier: Apache-2.0
// the synthesized objectWillChange emits nothing on subscription and once for a set of a published property.
// The public set observes the same behavior with other inputs in observable_object_emits_on_published_set.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_emits_on_published_set_other(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let model = Model("x")
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    r.record("after subscribe", count)
    model.number = "y"
    r.record("after set", count)
    withExtendedLifetime(cancellable) {}
}
