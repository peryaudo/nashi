// SPDX-License-Identifier: Apache-2.0
// A published optional property publishes nil as a value, through the Foundation name.
import Foundation
import ProbeKit

func probe_Foundation_CombineAliases_published_optional_values(_ r: Recorder) {
    final class Model: ObservableObject {
        @Published var label: String?
    }
    let model = Model()
    var received: [String] = []
    let cancellable = model.$label.sink { received.append($0 ?? "<nil>") }
    model.label = "a"
    model.label = nil
    r.record("received", received)
    withExtendedLifetime(cancellable) {}
}
