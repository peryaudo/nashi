// SPDX-License-Identifier: Apache-2.0
// after the set returns the property reads the new value, with a subscriber attached.
import Combine
import ProbeKit

func probe_Combine_Published_published_value_after_set_is_new(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    var count = 0
    let cancellable = model.$number.sink { _ in count += 1 }
    r.record("before", model.number)
    model.number = 2
    r.record("after", model.number)
    r.record("count", count)
    withExtendedLifetime(cancellable) {}
}
