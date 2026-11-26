// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether setting the property to the value it already has publishes again.
import Combine
import ProbeKit

func probe_Combine_Published_published_set_same_value_republishes(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    model.number = 1
    model.number = 1
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
