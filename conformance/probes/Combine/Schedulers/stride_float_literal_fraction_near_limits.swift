// SPDX-License-Identifier: Apache-2.0
// Bounds the end of the process of memo item S4: Stride(floatLiteral:) with large values an Int holds, two of them with a fraction (1e18, -1e18, 2^52 - 0.5, -(2^52 - 0.5)).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_float_literal_fraction_near_limits(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let values: [Double] = [1e18, -1e18, 4_503_599_627_370_495.5, -4_503_599_627_370_495.5]
    r.record("magnitudes", values.map { Stride(floatLiteral: $0).magnitude })
}
