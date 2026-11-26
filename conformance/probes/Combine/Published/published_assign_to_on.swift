// SPDX-License-Identifier: Apache-2.0
// assign(to:on:) naming a published property publishes each assigned value.
import Combine
import ProbeKit

func probe_Combine_Published_published_assign_to_on(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    let assigning = Just(2).assign(to: \Model.number, on: model)
    r.record("values", values)
    r.record("property", model.number)
    withExtendedLifetime((cancellable, assigning)) {}
}
