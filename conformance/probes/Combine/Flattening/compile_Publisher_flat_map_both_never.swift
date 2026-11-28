// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publisher.flatMap(maxPublishers:_:) where neither the receiver nor the inner publisher fails returns Publishers.FlatMap of the inner publisher and the receiver (iOS 14; which overload is selected is the compiler's, the result type is the same).
import Combine
import ProbeKit

func probe_Combine_Flattening_compile_Publisher_flat_map_both_never(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ upstream: PassthroughSubject<Int, Never>) {
        let plain: Publishers.FlatMap<Just<String>, PassthroughSubject<Int, Never>> = upstream.flatMap { Just(String($0)) }
        let limited: Publishers.FlatMap<Just<String>, PassthroughSubject<Int, Never>> = upstream.flatMap(maxPublishers: .max(1)) { Just(String($0)) }
        _ = (plain, limited)
    }
    r.record("compiles", true)
}
