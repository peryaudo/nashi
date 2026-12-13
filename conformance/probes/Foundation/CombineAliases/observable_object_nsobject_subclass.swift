// SPDX-License-Identifier: Apache-2.0
// A subclass of NSObject that conforms through the Foundation names emits when a published property is set.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_nsobject_subclass(_ r: Recorder) {
    final class Model: NSObject, ObservableObject {
        @Published var v = 0
    }
    let model = Model()
    var read: [Int] = []
    let cancellable = model.objectWillChange.sink { _ in read.append(model.v) }
    model.v = 1
    r.record("read", read)
    withExtendedLifetime(cancellable) {}
}
