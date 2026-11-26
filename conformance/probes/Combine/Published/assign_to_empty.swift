// SPDX-License-Identifier: Apache-2.0
// assign(to:) from a publisher that finishes without a value leaves the property as it was, and the property still publishes.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_empty(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    Empty<Int, Never>().assign(to: &model.$number)
    r.record("after assign", model.number)
    model.number = 2
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
