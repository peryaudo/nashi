// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.FlatMap.maxPublishers has the documented type.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_FlatMap_maxPublishers(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let get: (Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>>) -> Subscribers.Demand = { $0.maxPublishers }
    _ = get
    r.record("compiles", true)
}
