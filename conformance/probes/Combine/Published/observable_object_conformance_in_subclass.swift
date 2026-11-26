// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a published property of a superclass that does not conform makes the objectWillChange of a conforming subclass emit.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_conformance_in_subclass(_ r: Recorder) {
    class Base {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    final class Derived: Base, ObservableObject {
        @Published var extra: Int
        init(_ number: Int, _ extra: Int) {
            self.extra = extra
            super.init(number)
        }
    }
    let model = Derived(1, 2)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.extra = 4
    r.record("after the subclass property", count)
    model.number = 3
    r.record("after the superclass property", count)
    withExtendedLifetime(cancellable) {}
}
