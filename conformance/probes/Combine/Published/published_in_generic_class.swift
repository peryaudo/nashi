// SPDX-License-Identifier: Apache-2.0
// a published property of a generic class publishes the values of the type argument.
import Combine
import ProbeKit

func probe_Combine_Published_published_in_generic_class(_ r: Recorder) {
    final class Box<Value> {
        @Published var value: Value
        init(_ value: Value) {
            self.value = value
        }
    }
    let box = Box<Int>(1)
    var values: [Int] = []
    let cancellable = box.$value.sink { values.append($0) }
    box.value = 2
    r.record("values", values)
    r.record("property", box.value)
    withExtendedLifetime(cancellable) {}
}
