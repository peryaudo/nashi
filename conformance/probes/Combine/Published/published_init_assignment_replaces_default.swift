// SPDX-License-Identifier: Apache-2.0
// a value assigned in the initializer over a default value is the current value a later subscriber gets.
import Combine
import ProbeKit

func probe_Combine_Published_published_init_assignment_replaces_default(_ r: Recorder) {
    final class Model {
        @Published var number: Int = 1
        init() {
            number = 2
        }
    }
    let model = Model()
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    r.record("property", model.number)
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
