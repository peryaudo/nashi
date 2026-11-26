// SPDX-License-Identifier: Apache-2.0
// a set of each published property of the object emits once.
// The public set observes the same behavior with other inputs in observable_object_each_property_emits.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_each_property_emits_other(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: String
        @Published var other: String
        var plain: String
        init(_ number: String, _ other: String) {
            self.number = number
            self.other = other
            self.plain = number
        }
    }
    let model = Model("x", "y")
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.number = "z"
    r.record("after number", count)
    model.other = "w"
    r.record("after other", count)
    model.number = "x"
    r.record("after number again", count)
    withExtendedLifetime(cancellable) {}
}
