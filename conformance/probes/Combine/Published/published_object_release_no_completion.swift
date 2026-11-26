// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a subscriber of the $ publisher gets a completion when the object is deallocated.
import Combine
import ProbeKit

func probe_Combine_Published_published_object_release_no_completion(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    var model: Model? = Model(1)
    weak var weakModel: Model?
    weakModel = model
    var events: [String] = []
    let cancellable = model!.$number.sink(receiveCompletion: { _ in events.append("finished") }, receiveValue: { events.append("value \($0)") })
    model = nil
    r.record("object alive", weakModel != nil)
    r.record("events", events)
    withExtendedLifetime(cancellable) {}
}
