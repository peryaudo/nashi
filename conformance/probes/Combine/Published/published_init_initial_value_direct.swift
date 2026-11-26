// SPDX-License-Identifier: Apache-2.0
// a Published made with init(initialValue:) outside a class gives its value through projectedValue.
import Combine
import ProbeKit

func probe_Combine_Published_published_init_initial_value_direct(_ r: Recorder) {
    var published = Published(initialValue: 1)
    var values: [Int] = []
    let cancellable = published.projectedValue.sink { values.append($0) }
    r.record("values", values)
    withExtendedLifetime(cancellable) {}
}
