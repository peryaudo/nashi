// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.seconds(_:) with an Int for 3, 0, and -3 (memo item S6).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_seconds_int(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("magnitudes", [Stride.seconds(3).magnitude, Stride.seconds(0).magnitude, Stride.seconds(-3).magnitude])
}
