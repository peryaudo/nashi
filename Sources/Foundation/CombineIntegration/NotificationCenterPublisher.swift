// SPDX-License-Identifier: Apache-2.0
// The publisher of a notification center (docs/spec/Combine/FoundationIntegration.md, N1 to N12).
import Combine
import FoundationEssentials
internal import NashiRuntime

@available(iOS 13.0, *)
extension NotificationCenter {
    public func publisher(for name: Notification.Name, object: AnyObject? = nil) -> NotificationCenter.Publisher {
        nashiUnimplemented("NotificationCenter.publisher(for:object:)")
    }

    public struct Publisher: Combine.Publisher {
        public typealias Output = Notification
        public typealias Failure = Never

        public let center: NotificationCenter
        public let name: Notification.Name
        public let object: AnyObject?

        public init(center: NotificationCenter, name: Notification.Name, object: AnyObject? = nil) {
            nashiUnimplemented("NotificationCenter.Publisher.init(center:name:object:)")
        }

        public func receive<S>(subscriber: S) where S: Subscriber, S.Failure == Never, S.Input == Notification {
            nashiUnimplemented("NotificationCenter.Publisher.receive(subscriber:)")
        }
    }
}

@available(iOS 13.0, *)
extension NotificationCenter.Publisher: Equatable {
    public static func == (lhs: NotificationCenter.Publisher, rhs: NotificationCenter.Publisher) -> Bool {
        nashiUnimplemented("NotificationCenter.Publisher.==(_:_:)")
    }
}
