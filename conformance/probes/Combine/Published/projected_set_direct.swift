// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: what setting projectedValue of a Published outside a class to the publisher of another does to the value it gives.
import Combine
import ProbeKit

func probe_Combine_Published_projected_set_direct(_ r: Recorder) {
    var first = Published(initialValue: 1)
    var second = Published(initialValue: 2)
    first.projectedValue = second.projectedValue
    var values: [Int] = []
    let cancellable = first.projectedValue.sink { values.append($0) }
    Just(3).assign(to: &second.projectedValue)
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
