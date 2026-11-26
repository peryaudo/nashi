// SPDX-License-Identifier: Apache-2.0
// an optional property publishes nil and non-nil values alike.
import Combine
import ProbeKit

func probe_Combine_Published_published_optional_value_nil(_ r: Recorder) {
    final class Model {
        @Published var number: Int?
    }
    let model = Model()
    var values: [String] = []
    let cancellable = model.$number.sink { values.append(String(describing: $0)) }
    model.number = 1
    model.number = nil
    r.record("values", values)
    r.record("property is nil", model.number == nil)
    withExtendedLifetime(cancellable) {}
}
