// SPDX-License-Identifier: Apache-2.0
// an ObservableObjectPublisher erased to AnyPublisher delivers each send().
import Combine
import ProbeKit

func probe_Combine_Published_object_publisher_erased(_ r: Recorder) {
    let publisher = ObservableObjectPublisher()
    let erased: AnyPublisher<Void, Never> = publisher.eraseToAnyPublisher()
    var count = 0
    let cancellable = erased.sink { _ in count += 1 }
    for _ in 0..<2 { publisher.send() }
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
