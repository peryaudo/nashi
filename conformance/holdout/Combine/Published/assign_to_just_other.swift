// SPDX-License-Identifier: Apache-2.0
// assign(to:) with a publisher of one value sets the property to it and publishes it.
// The public set observes the same behavior with other inputs in assign_to_just.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_just_other(_ r: Recorder) {
    final class Model {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let model = Model("x")
    var values: [String] = []
    let cancellable = model.$number.sink { values.append($0) }
    Just("y").assign(to: &model.$number)
    r.record("property", model.number)
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
