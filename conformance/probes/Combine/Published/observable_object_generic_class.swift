// SPDX-License-Identifier: Apache-2.0
// a generic class with a published property emits objectWillChange for its sets.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_generic_class(_ r: Recorder) {
    final class Box<Value>: ObservableObject {
        @Published var value: Value
        init(_ value: Value) {
            self.value = value
        }
    }
    let box = Box<Int>(1)
    var count = 0
    let cancellable = box.objectWillChange.sink { _ in count += 1 }
    box.value = 2
    box.value = 3
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
