// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a set of a published property emits on a subject of another type the class declares as objectWillChange.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_custom_publisher_type(_ r: Recorder) {
    final class Model: ObservableObject {
        let objectWillChange = PassthroughSubject<Int, Never>()
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    func watch<Object: ObservableObject>(_ object: Object, _ note: @escaping (Object.ObjectWillChangePublisher.Output) -> Void) -> AnyCancellable {
        object.objectWillChange.sink(receiveValue: note)
    }
    let model = Model(1)
    var values: [Int] = []
    let cancellable = watch(model) { values.append($0) }
    model.number = 2
    r.record("after set", values)
    model.objectWillChange.send(3)
    r.record("after send", values)
    withExtendedLifetime(cancellable) {}
}
