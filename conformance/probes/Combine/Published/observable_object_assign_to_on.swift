// SPDX-License-Identifier: Apache-2.0
// a value assigned with assign(to:on:) to a published property emits objectWillChange.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_assign_to_on(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    let assigning = Just(2).assign(to: \Model.number, on: model)
    r.record("count", count)
    r.record("property", model.number)
    withExtendedLifetime((cancellable, assigning)) {}
}
