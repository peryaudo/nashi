// SPDX-License-Identifier: Apache-2.0
// The connectable publisher of a repeating timer (docs/spec/Combine/FoundationIntegration.md, T1 to T14).
import Combine
import FoundationEssentials
internal import NashiRuntime

@available(iOS 13.0, *)
extension Timer {
    public static func publish(every interval: TimeInterval, tolerance: TimeInterval? = nil, on runLoop: RunLoop, in mode: RunLoop.Mode, options: RunLoop.SchedulerOptions? = nil) -> Timer.TimerPublisher {
        TimerPublisher(interval: interval, runLoop: runLoop, mode: mode, options: options)
    }

    public final class TimerPublisher: ConnectablePublisher {
        public typealias Output = Date
        public typealias Failure = Never

        public final let interval: TimeInterval
        public final let tolerance: TimeInterval?
        public final let runLoop: RunLoop
        public final let mode: RunLoop.Mode
        public final let options: RunLoop.SchedulerOptions?

        private protocol TimerSubscription: Subscription {
            func offer(_ date: Date)
        }

        private final class Inner<S: Subscriber>: IntegrationSubscription<S>, TimerSubscription, @unchecked Sendable
            where S.Input == Date {}

        private let lock = NSLock()
        private var subscribers: [CombineIdentifier: any TimerSubscription] = [:]

        private func publishDate() {
            let sinks = lock.withLock { Array(subscribers.values) }
            let date = integrationDateNow()
            for sink in sinks { sink.offer(date) }
        }

        private func disconnect() {
            let removed = lock.withLock {
                let removed = Array(subscribers.values)
                subscribers.removeAll()
                return removed
            }
            for subscription in removed { subscription.cancel() }
        }

        public init(interval: TimeInterval, tolerance: TimeInterval? = nil, runLoop: RunLoop, mode: RunLoop.Mode, options: RunLoop.SchedulerOptions? = nil) {
            self.interval = interval
            self.tolerance = tolerance
            self.runLoop = runLoop
            self.mode = mode
            self.options = options
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Date {
            let subscription = Inner(subscriber)
            let id = subscription.combineIdentifier
            subscription.onCancel { [weak self] in
                guard let self else { return }
                _ = self.lock.withLock { self.subscribers.removeValue(forKey: id) }
            }
            lock.withLock { subscribers[id] = subscription }
            subscriber.receive(subscription: subscription)
        }

        public func connect() -> any Cancellable {
            let tick = IntegrationAction { [weak self] in self?.publishDate() }
            let timer = Timer(timeInterval: interval, repeats: true) { _ in tick.call() }
            timer.tolerance = tolerance ?? 0
            runLoop.add(timer, forMode: mode)
            return AnyCancellable { [weak self] in
                timer.invalidate()
                self?.disconnect()
            }
        }
    }
}
