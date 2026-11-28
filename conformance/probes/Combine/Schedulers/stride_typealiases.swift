// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.FloatLiteralType, ImmediateScheduler.SchedulerTimeType.Stride.IntegerLiteralType, ImmediateScheduler.SchedulerTimeType.Stride.Magnitude: FloatLiteralType, IntegerLiteralType, and Magnitude of the stride are Double, Int, and Int.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_typealiases(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    r.record("FloatLiteralType is Double", ObjectIdentifier(Stride.FloatLiteralType.self) == ObjectIdentifier(Double.self))
    r.record("IntegerLiteralType is Int", ObjectIdentifier(Stride.IntegerLiteralType.self) == ObjectIdentifier(Int.self))
    r.record("Magnitude is Int", ObjectIdentifier(Stride.Magnitude.self) == ObjectIdentifier(Int.self))
}
