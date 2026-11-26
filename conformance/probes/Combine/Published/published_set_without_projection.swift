// SPDX-License-Identifier: Apache-2.0
// a property whose $ publisher was never read stores what it is set to.
import Combine
import ProbeKit

func probe_Combine_Published_published_set_without_projection(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    r.record("initial", model.number)
    model.number = 2
    r.record("after first", model.number)
    model.number = 3
    r.record("after second", model.number)
}
