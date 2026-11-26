// SPDX-License-Identifier: Apache-2.0
// a subject attached to an ObservableObjectPublisher is sent each send().
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_subscribe_subject(_ r: Recorder) {
    let publisher = ObservableObjectPublisher()
    let subject = PassthroughSubject<Void, Never>()
    var count = 0
    let cancellable = subject.sink { _ in count += 1 }
    let link = publisher.subscribe(subject)
    publisher.send()
    publisher.send()
    r.record("count", count)
    withExtendedLifetime((cancellable, link)) {}
}
