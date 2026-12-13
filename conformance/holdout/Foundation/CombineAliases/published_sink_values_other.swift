// SPDX-License-Identifier: Apache-2.0
// U2: what a sink on a published string receives across changes and repeats.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_published_sink_values_other(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var title = "x"
    }
    let model = Model()
    var received: [String] = []
    let cancellable = model.$title.sink { received.append($0) }
    model.title = "x"
    model.title = "y"
    model.title = "x"
    r.record("received", received)
    withExtendedLifetime(cancellable) {}
}
