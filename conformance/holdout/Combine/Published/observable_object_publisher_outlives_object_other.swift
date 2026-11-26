// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a subscriber of objectWillChange gets a completion when the object is deallocated, and whether the publisher kept in a variable still delivers.
// The public set observes the same behavior with other inputs in observable_object_publisher_outlives_object.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_publisher_outlives_object_other(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    var model: Model? = Model("x")
    let publisher = model!.objectWillChange
    var events: [String] = []
    let cancellable = publisher.sink(receiveCompletion: { _ in events.append("finished") }, receiveValue: { _ in events.append("value") })
    model!.number = "y"
    model = nil
    r.record("after release", events)
    publisher.send()
    r.record("after send", events)
    withExtendedLifetime(cancellable) {}
}
