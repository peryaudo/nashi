// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride.seconds(_:) with an Int for 8, 0, and -8 (memo item S6).
// The public set observes the same behavior with other inputs in stride_seconds_int.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_seconds_int_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("magnitudes", [Stride.seconds(8).magnitude, Stride.seconds(0).magnitude, Stride.seconds(-8).magnitude])
}
