// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a live subscription to the $ publisher keeps the object alive.
import Combine
import ProbeKit

func probe_Combine_Published_published_sink_does_not_retain_object(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    weak var weakModel: Model?
    var values: [Int] = []
    func attach() -> AnyCancellable {
        let model = Model(1)
        weakModel = model
        return model.$number.sink { values.append($0) }
    }
    let cancellable = attach()
    r.record("object alive", weakModel != nil)
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
