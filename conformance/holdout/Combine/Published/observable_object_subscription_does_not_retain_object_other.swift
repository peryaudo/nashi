// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a live subscription to objectWillChange keeps the object alive.
// The public set observes the same behavior with other inputs in observable_object_subscription_does_not_retain_object.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_subscription_does_not_retain_object_other(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    weak var weakModel: Model?
    var count = 0
    func attach() -> AnyCancellable {
        let model = Model("x")
        weakModel = model
        return model.objectWillChange.sink { _ in count += 1 }
    }
    let cancellable = attach()
    r.record("object alive", weakModel != nil)
    withExtendedLifetime(cancellable) {}
}
