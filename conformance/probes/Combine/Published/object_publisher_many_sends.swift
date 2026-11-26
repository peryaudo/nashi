// SPDX-License-Identifier: Apache-2.0
// a long run of sends delivers one element each.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_many_sends(_ r: Recorder) {
    let publisher = ObservableObjectPublisher()
    var count = 0
    let cancellable = publisher.sink { _ in count += 1 }
    for _ in 0..<1000 { publisher.send() }
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
