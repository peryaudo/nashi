// SPDX-License-Identifier: Apache-2.0
// setting one published property publishes nothing on the other property of the same object.
import Combine
import ProbeKit

func probe_Combine_Published_published_two_properties_independent(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        @Published var other: Int
        init(_ number: Int, _ other: Int) {
            self.number = number
            self.other = other
        }
    }
    let model = Model(1, 2)
    var numbers: [Int] = []
    var others: [Int] = []
    let first = model.$number.sink { numbers.append($0) }
    let second = model.$other.sink { others.append($0) }
    model.other = 3
    r.record("numbers", numbers)
    r.record("others", others)
    withExtendedLifetime((first, second)) {}
}
