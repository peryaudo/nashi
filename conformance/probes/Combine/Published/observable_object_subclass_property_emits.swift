// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a published property a subclass adds makes the objectWillChange of the conforming superclass emit.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_subclass_property_emits(_ r: Recorder) {
    class Base: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    final class Derived: Base {
        @Published var extra: Int
        init(_ number: Int, _ extra: Int) {
            self.extra = extra
            super.init(number)
        }
    }
    let model = Derived(1, 2)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.number = 3
    r.record("after the superclass property", count)
    model.extra = 4
    r.record("after the subclass property", count)
    withExtendedLifetime(cancellable) {}
}
