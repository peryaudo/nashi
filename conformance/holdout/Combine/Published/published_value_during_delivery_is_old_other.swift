// SPDX-License-Identifier: Apache-2.0
// while the subscriber receives the new value, the property still reads the old one.
// The public set observes the same behavior with other inputs in published_value_during_delivery_is_old.
import Combine
import ProbeKit

func probe_Combine_Published_published_value_during_delivery_is_old_other(_ r: Recorder) {
    final class Model {
        @Published var number: String
        init(_ number: String) {
            self.number = number
        }
    }
    let model = Model("x")
    var seen: [String] = []
    let cancellable = model.$number.sink { [unowned model] in
        seen.append("received \($0), property \(model.number)")
    }
    model.number = "y"
    r.record("seen", seen)
    withExtendedLifetime(cancellable) {}
}
