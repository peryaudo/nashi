// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    public struct MeasureInterval<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Context.SchedulerTimeType.Stride

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let scheduler: Context

        public init(upstream: Upstream, scheduler: Context) {
            nashiUnimplemented("Publishers.MeasureInterval.init(upstream:scheduler:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == Context.SchedulerTimeType.Stride {
            nashiUnimplemented("Publishers.MeasureInterval.receive(subscriber:)")
        }
    }
}

extension Publisher {
    public func measureInterval<S>(using scheduler: S, options: S.SchedulerOptions? = nil) -> Publishers.MeasureInterval<Self, S> where S: Scheduler {
        nashiUnimplemented("Publisher.measureInterval(using:options:)")
    }
}
