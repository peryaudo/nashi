// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether setting a published property to the value it already has emits objectWillChange.
// The public set observes the same behavior with other inputs in observable_object_same_value_emits.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_same_value_emits_other(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let model = Model("x")
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.number = "x"
    model.number = "x"
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
