// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: how often objectWillChange emits for an append to an array held by a published property.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_array_append_in_place(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var items: [Int] = [1]
    }
    let model = Model()
    var counts: [Int] = []
    let cancellable = model.objectWillChange.sink { [unowned model] _ in counts.append(model.items.count) }
    model.items.append(2)
    model.items.append(3)
    r.record("item counts when emitted", counts)
    withExtendedLifetime(cancellable) {}
}
