// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what setting the $ property of one object to the $ publisher of another does to the values and publications of both.
import Combine
import ProbeKit

func probe_Combine_Published_projected_set_from_other_object(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let first = Model(1)
    let second = Model(2)
    first.$number = second.$number
    r.record("first after the set", first.number)
    var values: [Int] = []
    let cancellable = first.$number.sink { values.append($0) }
    second.number = 3
    r.record("first after the other changed", first.number)
    first.number = 4
    r.record("values", values)
    r.record("first", first.number)
    r.record("second", second.number)
    withExtendedLifetime(cancellable) {}
}
