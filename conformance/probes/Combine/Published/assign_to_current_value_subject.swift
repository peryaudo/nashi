// SPDX-License-Identifier: Apache-2.0
// assign(to:) from a CurrentValueSubject sets the property to the current value at once and to each later one.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_current_value_subject(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    let subject = CurrentValueSubject<Int, Never>(2)
    subject.assign(to: &model.$number)
    r.record("after assign", model.number)
    subject.send(3)
    r.record("after send", model.number)
    subject.value = 4
    r.record("after value set", model.number)
}
