// SPDX-License-Identifier: Apache-2.0
// a $ publisher erased to AnyPublisher gives the current value and each set.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_erase_to_any_publisher(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    let erased: AnyPublisher<Int, Never> = model.$number.eraseToAnyPublisher()
    var values: [Int] = []
    let cancellable = erased.sink { values.append($0) }
    model.number = 2
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
