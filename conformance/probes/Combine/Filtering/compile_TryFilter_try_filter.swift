// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.TryFilter.tryFilter(_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_TryFilter_try_filter(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ publisher: Publishers.TryFilter<PassthroughSubject<Int, Oops>>) {
        let fused: Publishers.TryFilter<PassthroughSubject<Int, Oops>> = publisher.tryFilter { x in if x < 0 { throw Oops.boom }; return x > 0 }
        _ = fused
    }
    r.record("compiles", true)
}
