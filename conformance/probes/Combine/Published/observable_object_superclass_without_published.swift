// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a published property of a subclass emits when the conforming superclass has no published property.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_superclass_without_published(_ r: Recorder) {
    class Base: ObservableObject {
        var plain: Int
        init(_ plain: Int) {
            self.plain = plain
        }
    }
    final class Derived: Base {
        @Published var extra: Int
        init(_ plain: Int, _ extra: Int) {
            self.extra = extra
            super.init(plain)
        }
    }
    let model = Derived(1, 2)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.extra = 3
    r.record("count", count)
    r.record("same object", model.objectWillChange === model.objectWillChange)
    withExtendedLifetime(cancellable) {}
}
