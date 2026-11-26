// SPDX-License-Identifier: Apache-2.0
// assign(to:) into the projectedValue of a Published outside a class changes the value its publisher gives.
import Combine
import ProbeKit

func probe_Combine_Published_assign_to_direct_struct(_ r: Recorder) {
    var published = Published(initialValue: 1)
    Just(2).assign(to: &published.projectedValue)
    var values: [Int] = []
    let cancellable = published.projectedValue.sink { values.append($0) }
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
