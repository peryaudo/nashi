// SPDX-License-Identifier: Apache-2.0
// a subscriber of the $ publisher receives the current value when it subscribes.
import Combine
import ProbeKit

func probe_Combine_Published_published_initial_value_on_subscribe(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
