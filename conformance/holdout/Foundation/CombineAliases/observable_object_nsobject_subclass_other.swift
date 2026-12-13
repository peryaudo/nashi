// SPDX-License-Identifier: Apache-2.0
// An NSObject subclass emits for each change of an array property marked Published.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_observable_object_nsobject_subclass_other(_ r: Recorder) {
    final class Model: NSObject, ObservableObject {
        @Published var items: [Int] = []
    }
    let model = Model()
    var counts: [Int] = []
    let cancellable = model.objectWillChange.sink { _ in counts.append(model.items.count) }
    model.items.append(9)
    model.items.append(4)
    r.record("counts", counts)
    withExtendedLifetime(cancellable) {}
}
