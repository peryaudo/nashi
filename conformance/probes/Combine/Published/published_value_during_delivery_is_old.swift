// SPDX-License-Identifier: Apache-2.0
// while the subscriber receives the new value, the property still reads the old one.
import Combine
import ProbeKit

func probe_Combine_Published_published_value_during_delivery_is_old(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var seen: [String] = []
    let cancellable = model.$number.sink { [unowned model] in
        seen.append("received \($0), property \(model.number)")
    }
    model.number = 2
    r.record("seen", seen)
    withExtendedLifetime(cancellable) {}
}
