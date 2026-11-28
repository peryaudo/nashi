// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

/// A type that says when and how a closure is executed.
public protocol Scheduler<SchedulerTimeType> {
    associatedtype SchedulerTimeType: Strideable where SchedulerTimeType.Stride: SchedulerTimeIntervalConvertible

    associatedtype SchedulerOptions

    var now: SchedulerTimeType { get }

    var minimumTolerance: SchedulerTimeType.Stride { get }

    func schedule(options: SchedulerOptions?, _ action: @escaping () -> Void)

    func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void)

    func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride, options: SchedulerOptions?, _ action: @escaping () -> Void) -> any Cancellable
}

extension Scheduler {
    public func schedule(_ action: @escaping () -> Void) {
        nashiUnimplemented("Scheduler.schedule(_:)")
    }

    public func schedule(after date: SchedulerTimeType, _ action: @escaping () -> Void) {
        nashiUnimplemented("Scheduler.schedule(after:_:)")
    }

    public func schedule(after date: SchedulerTimeType, tolerance: SchedulerTimeType.Stride, _ action: @escaping () -> Void) {
        nashiUnimplemented("Scheduler.schedule(after:tolerance:_:)")
    }

    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, _ action: @escaping () -> Void) -> any Cancellable {
        nashiUnimplemented("Scheduler.schedule(after:interval:_:)")
    }

    public func schedule(after date: SchedulerTimeType, interval: SchedulerTimeType.Stride, tolerance: SchedulerTimeType.Stride, _ action: @escaping () -> Void) -> any Cancellable {
        nashiUnimplemented("Scheduler.schedule(after:interval:tolerance:_:)")
    }
}
