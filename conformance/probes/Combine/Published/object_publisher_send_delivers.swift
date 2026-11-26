// SPDX-License-Identifier: Apache-2.0
// each send() delivers one element to a subscriber, and nothing is delivered on subscription.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_send_delivers(_ r: Recorder) {
    let publisher = ObservableObjectPublisher()
    var count = 0
    let cancellable = publisher.sink { _ in count += 1 }
    r.record("after subscribe", count)
    for _ in 0..<2 { publisher.send() }
    r.record("after sends", count)
    withExtendedLifetime(cancellable) {}
}
