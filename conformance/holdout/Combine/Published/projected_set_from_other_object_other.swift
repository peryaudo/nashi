// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what setting the $ property of one object to the $ publisher of another does to the values and publications of both.
// The public set observes the same behavior with other inputs in projected_set_from_other_object.
import Combine
import ProbeKit

func probe_Combine_Published_projected_set_from_other_object_other(_ r: Recorder) {
    final class Model {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let first = Model("x")
    let second = Model("y")
    first.$number = second.$number
    r.record("first after the set", first.number)
    var values: [String] = []
    let cancellable = first.$number.sink { values.append($0) }
    second.number = "z"
    r.record("first after the other changed", first.number)
    first.number = "w"
    r.record("values", values)
    r.record("first", first.number)
    r.record("second", second.number)
    withExtendedLifetime(cancellable) {}
}
