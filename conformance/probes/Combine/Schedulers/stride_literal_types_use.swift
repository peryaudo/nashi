// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.FloatLiteralType, ImmediateScheduler.SchedulerTimeType.Stride.IntegerLiteralType, ImmediateScheduler.SchedulerTimeType.Stride.init(floatLiteral:), ImmediateScheduler.SchedulerTimeType.Stride.init(integerLiteral:), ImmediateScheduler.SchedulerTimeType.Stride:ExpressibleByFloatLiteral, ImmediateScheduler.SchedulerTimeType.Stride:ExpressibleByIntegerLiteral: values of FloatLiteralType and IntegerLiteralType given to the literal initializers.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_literal_types_use(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    let float: Stride.FloatLiteralType = 4.75
    let integer: Stride.IntegerLiteralType = 8
    r.record("float", Stride(floatLiteral: float).magnitude)
    r.record("integer", Stride(integerLiteral: integer).magnitude)
    r.record("float bounds", [Stride(floatLiteral: Stride.FloatLiteralType(Int32.max)).magnitude, Stride(floatLiteral: -Stride.FloatLiteralType(Int32.max)).magnitude])
}
