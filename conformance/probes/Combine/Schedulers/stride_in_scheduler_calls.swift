// SPDX-License-Identifier: Apache-2.0
// Probe of ImmediateScheduler.SchedulerTimeType.Stride.init(floatLiteral:), ImmediateScheduler.SchedulerTimeType.Stride.init(integerLiteral:), ImmediateScheduler.schedule(after:tolerance:options:_:), ImmediateScheduler.SchedulerTimeType.Stride.FloatLiteralType, ImmediateScheduler.SchedulerTimeType.Stride.IntegerLiteralType, ImmediateScheduler.SchedulerTimeType.Stride:ExpressibleByFloatLiteral, ImmediateScheduler.SchedulerTimeType.Stride:ExpressibleByIntegerLiteral: strides written as literals and conversions passed to the schedule methods of ImmediateScheduler.
import Combine
import ProbeKit

func probe_Combine_Schedulers_stride_in_scheduler_calls(_ r: Recorder) {
    typealias Stride = ImmediateScheduler.SchedulerTimeType.Stride
    var order: [String] = []
    let shared = ImmediateScheduler.shared
    shared.schedule(after: shared.now, tolerance: 2.5, options: nil) { order.append("float literal") }
    shared.schedule(after: shared.now, tolerance: 3, options: nil) { order.append("integer literal") }
    shared.schedule(after: shared.now, tolerance: .nanoseconds(10), options: nil) { order.append("nanoseconds") }
    r.record("order", order)
}
