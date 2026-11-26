// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether assign(to:) into a copy of the $ publisher held in a variable sets the property the copy came from.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_publisher_copy(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = model.$number.sink { values.append($0) }
    var copy = model.$number
    Just(2).assign(to: &copy)
    r.record("property", model.number)
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
