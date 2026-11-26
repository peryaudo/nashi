// SPDX-License-Identifier: Apache-2.0
// assign(to:) with a publisher of one value sets the property to it and publishes it.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_just(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    Just(2).assign(to: &model.$number)
    r.record("property", model.number)
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
