// SPDX-License-Identifier: Apache-2.0
// published properties of a class and of its subclass each publish through an instance of the subclass.
import Combine
import ProbeKit

func probe_Combine_Published_published_in_subclass(_ r: Recorder) {
    class Base {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    final class Derived: Base {
        @Published var extra: Int
        init(_ number: Int, _ extra: Int) {
            self.extra = extra
            super.init(number)
        }
    }
    let model = Derived(1, 2)
    var numbers: [Int] = []
    var extras: [Int] = []
    let first = model.$number.sink { numbers.append($0) }
    let second = model.$extra.sink { extras.append($0) }
    model.number = 3
    model.extra = 4
    r.record("numbers", numbers)
    r.record("extras", extras)
    withExtendedLifetime((first, second)) {}
}
