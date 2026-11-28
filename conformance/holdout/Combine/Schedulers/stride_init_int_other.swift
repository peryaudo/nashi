// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(_:) for 12, 0, and -40 (memo item S1).
// The public set observes the same behavior with other inputs in stride_init_int.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_int_other(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("magnitudes", [Stride(12).magnitude, Stride(0).magnitude, Stride(-40).magnitude])
}
