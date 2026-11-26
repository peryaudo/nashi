// SPDX-License-Identifier: Apache-2.0
// assign(to:) from one published property into another of the same object copies the current value and each later one.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_between_properties(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        @Published var other: Int
        init(_ number: Int, _ other: Int) {
            self.number = number
            self.other = other
        }
    }
    let model = Model(1, 2)
    model.$number.assign(to: &model.$other)
    r.record("after assign", model.other)
    model.number = 3
    r.record("after set", model.other)
    r.record("number", model.number)
}
