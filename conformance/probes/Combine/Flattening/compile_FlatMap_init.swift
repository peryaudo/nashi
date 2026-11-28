// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.FlatMap.init(upstream:maxPublishers:transform:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_FlatMap_init(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    let make: (PassthroughSubject<Int, Oops>, Subscribers.Demand, @escaping (Int) -> PassthroughSubject<String, Oops>) -> Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>> = Publishers.FlatMap<PassthroughSubject<String, Oops>, PassthroughSubject<Int, Oops>>.init(upstream:maxPublishers:transform:)
    _ = make
    r.record("compiles", true)
}
