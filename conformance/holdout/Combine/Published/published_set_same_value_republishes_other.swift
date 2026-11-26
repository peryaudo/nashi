// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether setting the property to the value it already has publishes again.
// The public set observes the same behavior with other inputs in published_set_same_value_republishes.
import Combine
import ProbeKit

func probe_Combine_Published_published_set_same_value_republishes_other(_ r: Recorder) {
    final class Model {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let model = Model("x")
    var values: [String] = []
    let cancellable = model.$number.sink { values.append($0) }
    model.number = "x"
    model.number = "x"
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
