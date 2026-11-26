// SPDX-License-Identifier: Apache-2.0
// a set on one object emits nothing on the objectWillChange of another object of the same class.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_two_instances_independent(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let one = Model(1)
    let two = Model(2)
    var ones = 0
    var twos = 0
    let first = one.objectWillChange.sink { _ in ones += 1 }
    let second = two.objectWillChange.sink { _ in twos += 1 }
    two.number = 3
    r.record("ones", ones)
    r.record("twos", twos)
    r.record("same publisher", one.objectWillChange === two.objectWillChange)
    withExtendedLifetime((first, second)) {}
}
