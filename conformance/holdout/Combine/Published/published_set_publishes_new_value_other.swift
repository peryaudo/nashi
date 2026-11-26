// SPDX-License-Identifier: Apache-2.0
// each value set on the property goes to the subscriber, and the property holds the last one.
// The public set observes the same behavior with other inputs in published_set_publishes_new_value.
import Combine
import ProbeKit

func probe_Combine_Published_published_set_publishes_new_value_other(_ r: Recorder) {
    final class Model {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let model = Model("x")
    var values: [String] = []
    let cancellable = model.$number.sink { values.append($0) }
    model.number = "y"
    model.number = "z"
    r.record("values", values)
    r.record("property", model.number)
    withExtendedLifetime(cancellable) {}
}
