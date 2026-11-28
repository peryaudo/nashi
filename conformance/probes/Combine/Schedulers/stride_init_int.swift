// SPDX-License-Identifier: Apache-2.0
// Unspecified in the documentation: magnitude of Stride(_:) for 5, 0, and -3 (memo item S1).
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_init_int(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("magnitudes", [Stride(5).magnitude, Stride(0).magnitude, Stride(-3).magnitude])
}
