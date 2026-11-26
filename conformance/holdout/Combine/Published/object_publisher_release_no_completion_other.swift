// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a subscriber gets a completion when the last reference of the program to the publisher goes.
// The public set observes the same behavior with other inputs in object_publisher_release_no_completion.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_release_no_completion_other(_ r: Recorder) {
    var publisher: ObservableObjectPublisher? = ObservableObjectPublisher()
    var events: [String] = []
    let cancellable = publisher!.sink(receiveCompletion: { _ in events.append("finished") }, receiveValue: { _ in events.append("value") })
    for _ in 0..<2 { publisher!.send() }
    publisher = nil
    r.record("events", events)
    withExtendedLifetime(cancellable) {}
}
