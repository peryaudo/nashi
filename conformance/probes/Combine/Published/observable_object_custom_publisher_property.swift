// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a set of a published property emits on an ObservableObjectPublisher the class declares itself as objectWillChange.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_custom_publisher_property(_ r: Recorder) {
    final class Model: ObservableObject {
        let objectWillChange = ObservableObjectPublisher()
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.number = 2
    r.record("after set", count)
    model.objectWillChange.send()
    r.record("after send", count)
    withExtendedLifetime(cancellable) {}
}
