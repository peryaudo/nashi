// SPDX-License-Identifier: Apache-2.0
// U2: the value a sink on objectWillChange reads for a new value and for an equal value.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_object_will_change_reads_value(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var value = 20
    }
    let model = Model()
    var read: [Int] = []
    let cancellable = model.objectWillChange.sink { _ in read.append(model.value) }
    model.value = 25
    r.record("after_first_set", read)
    model.value = 25
    r.record("after_second_set", read)
    withExtendedLifetime(cancellable) {}
}
