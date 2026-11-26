// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: whether a send() on a later read of objectWillChange reaches a subscriber of an earlier read, for an object without published properties.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_without_published_send_reaches_subscriber(_ r: Recorder) {
    final class Model: ObservableObject {
        var plain: Int
        init(_ plain: Int) {
            self.plain = plain
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.objectWillChange.send()
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
