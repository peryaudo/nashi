// SPDX-License-Identifier: Apache-2.0
// a property with a default value starts with it, and its publisher gives it first.
import Combine
import ProbeKit

func probe_Combine_Published_published_default_value(_ r: Recorder) {
    final class Model {
        @Published var number: Int = 1
    }
    let model = Model()
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    r.record("property", model.number)
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
