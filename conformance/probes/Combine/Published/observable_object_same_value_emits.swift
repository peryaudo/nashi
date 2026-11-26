// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether setting a published property to the value it already has emits objectWillChange.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_same_value_emits(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.number = 1
    model.number = 1
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
