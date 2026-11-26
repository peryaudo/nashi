// SPDX-License-Identifier: Apache-2.0
// a set of a property that is not marked @Published emits nothing.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_unpublished_property_silent(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        @Published var other: Int
        var plain: Int
        init(_ number: Int, _ other: Int) {
            self.number = number
            self.other = other
            self.plain = number
        }
    }
    let model = Model(1, 2)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.plain = 3
    r.record("count", count)
    r.record("plain", model.plain)
    withExtendedLifetime(cancellable) {}
}
