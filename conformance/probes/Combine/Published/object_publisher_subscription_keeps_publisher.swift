// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a live subscription keeps the publisher alive when the program no longer refers to it.
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_subscription_keeps_publisher(_ r: Recorder) {
    var publisher: ObservableObjectPublisher? = ObservableObjectPublisher()
    weak var weakPublisher: ObservableObjectPublisher?
    weakPublisher = publisher
    var count = 0
    let cancellable = publisher!.sink { _ in count += 1 }
    publisher = nil
    r.record("publisher alive", weakPublisher != nil)
    withExtendedLifetime(cancellable) {}
}
