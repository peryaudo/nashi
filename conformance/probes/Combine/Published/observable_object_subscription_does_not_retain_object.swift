// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a live subscription to objectWillChange keeps the object alive.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_subscription_does_not_retain_object(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    weak var weakModel: Model?
    var count = 0
    func attach() -> AnyCancellable {
        let model = Model(1)
        weakModel = model
        return model.objectWillChange.sink { _ in count += 1 }
    }
    let cancellable = attach()
    r.record("object alive", weakModel != nil)
    withExtendedLifetime(cancellable) {}
}
