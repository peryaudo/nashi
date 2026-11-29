// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    public struct Throttle<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = Upstream.Output

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let interval: Context.SchedulerTimeType.Stride

        public let scheduler: Context

        public let latest: Bool

        public init(upstream: Upstream, interval: Context.SchedulerTimeType.Stride, scheduler: Context, latest: Bool) {
            nashiUnimplemented("Publishers.Throttle.init(upstream:interval:scheduler:latest:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, Upstream.Output == S.Input {
            nashiUnimplemented("Publishers.Throttle.receive(subscriber:)")
        }
    }
}

extension Publisher {
    public func throttle<S>(for interval: S.SchedulerTimeType.Stride, scheduler: S, latest: Bool) -> Publishers.Throttle<Self, S> where S: Scheduler {
        nashiUnimplemented("Publisher.throttle(for:scheduler:latest:)")
    }
}
