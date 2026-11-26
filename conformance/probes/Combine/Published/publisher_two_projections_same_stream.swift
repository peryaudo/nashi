// SPDX-License-Identifier: Apache-2.0
// two publishers read from the same property at different times both publish its later values.
import Combine
import ProbeKit

func probe_Combine_Published_publisher_two_projections_same_stream(_ r: Recorder) {
    final class Model {
        @Published var number: Int
        init(_ number: Int) {
            self.number = number
        }
    }
    let model = Model(1)
    let early = model.$number
    model.number = 2
    let late = model.$number
    var earlyValues: [Int] = []
    var lateValues: [Int] = []
    let first = early.sink { earlyValues.append($0) }
    let second = late.sink { lateValues.append($0) }
    model.number = 3
    r.record("early", earlyValues)
    r.record("late", lateValues)
    withExtendedLifetime((first, second)) {}
}
