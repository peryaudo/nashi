// SPDX-License-Identifier: Apache-2.0
// U2: what a sink on a published property receives for a new value and for an equal value.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_published_sink_values(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var value = 20
    }
    let model = Model()
    var received: [Int] = []
    let cancellable = model.$value.sink { received.append($0) }
    model.value = 25
    r.record("after_first_set", received)
    model.value = 25
    r.record("after_second_set", received)
    withExtendedLifetime(cancellable) {}
}
