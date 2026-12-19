// SPDX-License-Identifier: Apache-2.0

import NashiRuntime

extension Publishers {
    public enum TimeGroupingStrategy<Context> where Context: Scheduler {
        case byTime(Context, Context.SchedulerTimeType.Stride)

        case byTimeOrCount(Context, Context.SchedulerTimeType.Stride, Int)
    }

    public struct CollectByTime<Upstream, Context>: Publisher where Upstream: Publisher, Context: Scheduler {
        public typealias Output = [Upstream.Output]

        public typealias Failure = Upstream.Failure

        public let upstream: Upstream

        public let strategy: Publishers.TimeGroupingStrategy<Context>

        public let options: Context.SchedulerOptions?

        public init(upstream: Upstream, strategy: Publishers.TimeGroupingStrategy<Context>, options: Context.SchedulerOptions?) {
            nashiUnimplemented("Publishers.CollectByTime.init(upstream:strategy:options:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, Upstream.Failure == S.Failure, S.Input == [Upstream.Output] {
            nashiUnimplemented("Publishers.CollectByTime.receive(subscriber:)")
        }
    }
}

extension Publisher {
    public func collect<S>(_ strategy: Publishers.TimeGroupingStrategy<S>, options: S.SchedulerOptions? = nil) -> Publishers.CollectByTime<Self, S> where S: Scheduler {
        nashiUnimplemented("Publisher.collect(_:options:)")
    }
}
