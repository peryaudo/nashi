// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a $ publisher kept in a variable keeps the object alive.
import Combine
import ProbeKit

func probe_Combine_Published_published_publisher_does_not_retain_object(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    weak var weakModel: Model?
    func take() -> Published<Int>.Publisher {
        let model = Model(1)
        weakModel = model
        return model.$number
    }
    let publisher = take()
    r.record("object alive", weakModel != nil)
    withExtendedLifetime(publisher) {}
}
