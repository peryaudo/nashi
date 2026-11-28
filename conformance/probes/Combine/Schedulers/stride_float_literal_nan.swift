// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: Stride(floatLiteral: Double.nan), as the last step (memo item S4).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_float_literal_nan(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("before", true)
    let stride = Stride(floatLiteral: Double.nan)
    r.record("returned", true)
    r.record("magnitude", stride.magnitude)
}
