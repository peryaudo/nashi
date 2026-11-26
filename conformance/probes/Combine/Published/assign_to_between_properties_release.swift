// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether an object one of whose published properties is assigned into another is still deallocated when the last reference goes.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_between_properties_release(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        @Published var other: Int
        init(_ number: Int, _ other: Int) {
            self.number = number
            self.other = other
        }
    }
    weak var weakModel: Model?
    do {
        let model = Model(1, 2)
        weakModel = model
        model.$number.assign(to: &model.$other)
        model.number = 3
    }
    r.record("object alive", weakModel != nil)
}
