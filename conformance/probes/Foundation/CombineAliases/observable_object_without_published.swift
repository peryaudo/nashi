// SPDX-License-Identifier: Apache-2.0
// A conforming class without a published property emits only when its publisher is told to send.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_without_published(_ r: Recorder) {
    final class Model: ObservableObject {
        var plain = 0
    }
    let model = Model()
    var count = 0
    let cancellable = model.objectWillChange.sink { _ in count += 1 }
    model.plain = 4
    r.record("after_set", count)
    model.objectWillChange.send()
    r.record("after_send", count)
    withExtendedLifetime(cancellable) {}
}
