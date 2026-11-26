// SPDX-License-Identifier: Apache-2.0
// when objectWillChange emits, the property still reads the old value.
import Combine
import ProbeKit

func probe_Combine_Published_observable_object_emits_before_change(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var seen: [String] = []
    let cancellable = model.objectWillChange.sink { [unowned model] _ in
        seen.append("will change, property \(model.number)")
    }
    model.number = 2
    seen.append("after, property \(model.number)")
    r.record("seen", seen)
    withExtendedLifetime(cancellable) {}
}
