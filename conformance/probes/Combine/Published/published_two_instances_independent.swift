// SPDX-License-Identifier: Apache-2.0
// setting the property of one object publishes nothing on the same property of another object.
import Combine
import ProbeKit

func probe_Combine_Published_published_two_instances_independent(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let one = Model(1)
    let two = Model(2)
    var ones: [Int] = []
    var twos: [Int] = []
    let first = one.$number.sink { ones.append($0) }
    let second = two.$number.sink { twos.append($0) }
    two.number = 3
    r.record("ones", ones)
    r.record("twos", twos)
    withExtendedLifetime((first, second)) {}
}
