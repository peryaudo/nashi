// SPDX-License-Identifier: Apache-2.0
// a send() without subscribers is not kept for a later subscriber.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_send_without_subscribers(_ r: Recorder) {
    let publisher = ObservableObjectPublisher()
    for _ in 0..<1 { publisher.send() }
    var count = 0
    let cancellable = publisher.sink { _ in count += 1 }
    r.record("after subscribe", count)
    publisher.send()
    r.record("after send", count)
    withExtendedLifetime(cancellable) {}
}
