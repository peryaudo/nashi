// SPDX-License-Identifier: Apache-2.0
// The connectable publisher of a repeating timer (docs/spec/Combine/FoundationIntegration.md, T1 to T14).
import Combine
import FoundationEssentials
internal import NashiRuntime

@available(iOS 13.0, *)
extension Timer {
    public static func publish(every interval: TimeInterval, tolerance: TimeInterval? = nil, on runLoop: RunLoop, in mode: RunLoop.Mode, options: RunLoop.SchedulerOptions? = nil) -> Timer.TimerPublisher {
        nashiUnimplemented("Timer.publish(every:tolerance:on:in:options:)")
    }

    public final class TimerPublisher: ConnectablePublisher {
        public typealias Output = Date
        public typealias Failure = Never

        public final let interval: TimeInterval
        public final let tolerance: TimeInterval?
        public final let runLoop: RunLoop
        public final let mode: RunLoop.Mode
        public final let options: RunLoop.SchedulerOptions?

        public init(interval: TimeInterval, tolerance: TimeInterval? = nil, runLoop: RunLoop, mode: RunLoop.Mode, options: RunLoop.SchedulerOptions? = nil) {
            nashiUnimplemented("Timer.TimerPublisher.init(interval:tolerance:runLoop:mode:options:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Date {
            nashiUnimplemented("Timer.TimerPublisher.receive(subscriber:)")
        }

        public func connect() -> any Cancellable {
            nashiUnimplemented("Timer.TimerPublisher.connect()")
        }
    }
}
