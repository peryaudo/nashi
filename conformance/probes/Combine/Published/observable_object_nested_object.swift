// SPDX-License-Identifier: Apache-2.0
// a change of a published property of an object held in a published property emits on the inner object only; replacing the inner object emits on the outer.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_nested_object(_ r: Recorder) {
    final class Child: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    final class Model: ObservableObject {
        @Published var child: Child
        init(_ child: Child) {
            self.child = child
        }
    }
    let model = Model(Child(1))
    var outer = 0
    var inner = 0
    let first = model.objectWillChange.sink { _ in outer += 1 }
    let second = model.child.objectWillChange.sink { _ in inner += 1 }
    model.child.number = 2
    r.record("outer after the inner change", outer)
    r.record("inner after the inner change", inner)
    model.child = Child(3)
    r.record("outer after the replacement", outer)
    withExtendedLifetime((first, second)) {}
}
