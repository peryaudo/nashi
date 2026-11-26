// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a subscriber of objectWillChange gets a completion when the object is deallocated, and whether the publisher kept in a variable still delivers.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_publisher_outlives_object(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    var model: Model? = Model(1)
    let publisher = model!.objectWillChange
    var events: [String] = []
    let cancellable = publisher.sink(receiveCompletion: { _ in events.append("finished") }, receiveValue: { _ in events.append("value") })
    model!.number = 2
    model = nil
    r.record("after release", events)
    publisher.send()
    r.record("after send", events)
    withExtendedLifetime(cancellable) {}
}
