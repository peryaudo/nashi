// SPDX-License-Identifier: Apache-2.0
// a class that declares its own objectWillChange and sends on it by hand reaches a subscriber that goes through the protocol.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_custom_publisher_manual(_ r: Recorder) {
    final class Model: ObservableObject {
        let objectWillChange = ObservableObjectPublisher()
        var number: Int {
            willSet { objectWillChange.send() }
        }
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
    model.number = 3
    r.record("count", count)
    r.record("same object", model.objectWillChange === model.objectWillChange)
    withExtendedLifetime(cancellable) {}
}
