// SPDX-License-Identifier: Apache-2.0
// The publisher of a notification center (docs/spec/Combine/FoundationIntegration.md, N1 to N12).
import Combine
import FoundationEssentials
import ObjectiveC
internal import NashiRuntime

@available(iOS 13.0, *)
extension NotificationCenter {
    public func publisher(for name: Notification.Name, object: AnyObject? = nil) -> NotificationCenter.Publisher {
        Publisher(center: self, name: name, object: object)
    }

    public struct Publisher: Combine.Publisher {
        public typealias Output = Notification
        public typealias Failure = Never

        public let center: NotificationCenter
        public let name: Notification.Name
        public let object: AnyObject?

        public init(center: NotificationCenter, name: Notification.Name, object: AnyObject? = nil) {
            self.center = center
            self.name = name
            self.object = object
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Notification {
            let subscription = IntegrationSubscription(subscriber, description: "NotificationCenter Observer")
            let token = center.addObserver(forName: name, object: object, queue: nil) { [weak subscription] value in
                subscription?.offer(value)
            }
            subscription.onCancel { [center] in center.removeObserver(token) }
            subscriber.receive(subscription: subscription)
        }
    }
}

@available(iOS 13.0, *)
extension NotificationCenter.Publisher: Equatable {
    public static func == (lhs: NotificationCenter.Publisher, rhs: NotificationCenter.Publisher) -> Bool {
        lhs.center === rhs.center && lhs.name == rhs.name && lhs.object === rhs.object
    }
}

// Demand is debited before delivery so a synchronous post or setter can reenter.
internal class IntegrationSubscription<Downstream: Subscriber>: Subscription, CustomStringConvertible, @unchecked Sendable {
    private let label: String?
    var description: String { label ?? String(reflecting: type(of: self)) }
    private let lock = NSLock()
    private let deliveryLock = NSRecursiveLock()
    private var downstream: Downstream?
    private var demand: Subscribers.Demand = .none
    private var cleanup: (() -> Void)?
    private var retainsInitial: Bool
    private let consumesEmptyRequest: Bool
    private var initial: Downstream.Input?

    init(_ downstream: Downstream, description: String? = nil, retainsInitial: Bool = false, consumesEmptyRequest: Bool = false) {
        self.downstream = downstream
        label = description
        self.retainsInitial = retainsInitial
        self.consumesEmptyRequest = consumesEmptyRequest
    }

    func onCancel(_ cleanup: @escaping () -> Void) {
        let active = lock.withLock {
            guard downstream != nil else { return false }
            self.cleanup = cleanup
            return true
        }
        if !active { cleanup() }
    }

    func request(_ amount: Subscribers.Demand) {
        deliveryLock.withLock {
            let pending = lock.withLock { () -> (Downstream, Downstream.Input)? in
                guard let downstream, amount > .none else { return nil }
                demand += amount
                if let initial {
                    self.initial = nil
                    demand -= .max(1)
                    return (downstream, initial)
                }
                if consumesEmptyRequest { demand -= .max(1) }
                return nil
            }
            if let (downstream, value) = pending { deliver(value, to: downstream) }
        }
    }

    func offer(_ value: Downstream.Input) {
        deliveryLock.withLock {
            let recipient = lock.withLock { () -> Downstream? in
                defer { retainsInitial = false }
                guard let downstream else { return nil }
                guard demand > .none else {
                    if retainsInitial { initial = .some(value) }
                    return nil
                }
                demand -= .max(1)
                return downstream
            }
            if let recipient { deliver(value, to: recipient) }
        }
    }

    private func deliver(_ value: Downstream.Input, to recipient: Downstream) {
        let additional = recipient.receive(value)
        lock.withLock {
            if downstream != nil { demand += additional }
        }
    }

    func cancel() {
        let (recipient, value, cleanup) = lock.withLock {
            let released = (downstream, initial, self.cleanup)
            downstream = nil
            initial = nil
            self.cleanup = nil
            return released
        }
        cleanup?()
        withExtendedLifetime((recipient, value)) {}
    }

    deinit { cancel() }
}
