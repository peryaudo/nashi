// SPDX-License-Identifier: Apache-2.0
// a set of each published property of the object emits once.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_each_property_emits(_ r: Recorder) {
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
    model.number = 3
    r.record("after number", count)
    model.other = 4
    r.record("after other", count)
    model.number = 1
    r.record("after number again", count)
    withExtendedLifetime(cancellable) {}
}
