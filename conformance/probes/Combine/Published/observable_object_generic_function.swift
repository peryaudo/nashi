// SPDX-License-Identifier: Apache-2.0
// objectWillChange reached through the protocol from generic code emits for a set of a published property.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_generic_function(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    func watch<Object: ObservableObject>(_ object: Object, _ note: @escaping () -> Void) -> AnyCancellable {
        object.objectWillChange.sink { _ in note() }
    }
    let model = Model(1)
    var count = 0
    let cancellable = watch(model) { count += 1 }
    model.number = 2
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
