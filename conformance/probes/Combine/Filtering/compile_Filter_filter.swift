// SPDX-License-Identifier: Apache-2.0
// Compile probe: Publishers.Filter.filter(_:) has the documented type.
import Combine
import ProbeKit

func probe_Combine_Filtering_compile_Filter_filter(_ r: Recorder) {
    enum Oops: Error, Equatable {
        case boom
        case bang
    }
    func use(_ publisher: Publishers.Filter<PassthroughSubject<Int, Oops>>) {
        let fused: Publishers.Filter<PassthroughSubject<Int, Oops>> = publisher.filter { x in x > 0 }
        _ = fused
    }
    r.record("compiles", true)
}
