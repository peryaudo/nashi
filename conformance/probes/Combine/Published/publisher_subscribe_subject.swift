// SPDX-License-Identifier: Apache-2.0
// a subject attached to a $ publisher is sent the current value and each set.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_subscribe_subject(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    let subject = PassthroughSubject<Int, Never>()
    var values: [Int] = []
    let cancellable = subject.sink { values.append($0) }
    let link = model.$number.subscribe(subject)
    model.number = 2
    r.record("values", values)
    withExtendedLifetime((cancellable, link)) {}
}
