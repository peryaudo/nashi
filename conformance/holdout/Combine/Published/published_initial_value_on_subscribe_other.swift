// SPDX-License-Identifier: Apache-2.0
// a subscriber of the $ publisher receives the current value when it subscribes.
// The public set observes the same behavior with other inputs in published_initial_value_on_subscribe.
import Combine
import ProbeKit

func probe_Combine_Published_published_initial_value_on_subscribe_other(_ r: Recorder) {
    final class Model {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let model = Model("x")
    var values: [String] = []
    let cancellable = model.$number.sink { values.append($0) }
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
