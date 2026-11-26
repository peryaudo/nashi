// SPDX-License-Identifier: Apache-2.0
// each value set on the property goes to the subscriber, and the property holds the last one.
import Combine
import ProbeKit

func probe_Combine_Published_published_set_publishes_new_value(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    model.number = 2
    model.number = 3
    r.record("values", values)
    r.record("property", model.number)
    withExtendedLifetime(cancellable) {}
}
