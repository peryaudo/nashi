// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a published property a subclass adds makes the objectWillChange of the conforming superclass emit.
// The public set observes the same behavior with other inputs in observable_object_subclass_property_emits.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_subclass_property_emits_other(_ r: Recorder) {
    class Base: ObservableObject {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    final class Derived: Base {
        @Published var extra: String
        init(_ number: String, _ extra: String) {
            self.extra = extra
            super.init(number)
        }
    }
    let model = Derived("x", "y")
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.number = "z"
    r.record("after the superclass property", count)
    model.extra = "w"
    r.record("after the subclass property", count)
    withExtendedLifetime(cancellable) {}
}
