// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a subscriber attached before the $ property was set to another publisher still receives the sets of its property.
import Combine
import ProbeKit

func probe_Combine_Published_projected_set_keeps_subscribers(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let first = Model(1)
    let second = Model(2)
    var values: [Int] = []
    let cancellable = first.$number.sink { values.append($0) }
    first.$number = second.$number
    second.number = 3
    first.number = 4
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
