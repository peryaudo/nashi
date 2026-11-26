// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what a $ publisher kept past the deallocation of its object gives a new subscriber.
import Combine
import ProbeKit

func probe_Combine_Published_published_publisher_after_object_release(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    func take() -> Published<Int>.Publisher {
        let model = Model(1)
        model.number = 2
        return model.$number
    }
    let publisher = take()
    var events: [String] = []
    let cancellable = publisher.sink(receiveCompletion: { _ in events.append("finished") }, receiveValue: { events.append("value \($0)") })
    r.record("events", events)
    withExtendedLifetime(cancellable) {}
}
