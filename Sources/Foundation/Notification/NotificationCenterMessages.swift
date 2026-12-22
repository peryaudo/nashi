// SPDX-License-Identifier: Apache-2.0
// The typed messages of a notification center (docs/spec/Foundation/NotificationCenterMessages.md):
// https://developer.apple.com/documentation/foundation/notification-center-messages and the
// pages of the members.

import FoundationEssentials
internal import NashiRuntime

@available(iOS 26.0, *)
extension NotificationCenter {
    public protocol MainActorMessage: SendableMetatype {
        associatedtype Subject

        static var name: Notification.Name { get }

        @MainActor static func makeMessage(_ notification: Notification) -> Self?

        @MainActor static func makeNotification(_ message: Self) -> Notification
    }

    public protocol AsyncMessage: Sendable {
        associatedtype Subject

        static var name: Notification.Name { get }

        static func makeMessage(_ notification: Notification) -> Self?

        static func makeNotification(_ message: Self) -> Notification
    }

    public protocol MessageIdentifier {
        associatedtype MessageType
    }

    public struct BaseMessageIdentifier<MessageType>: MessageIdentifier, Sendable {
        public init() where MessageType: MainActorMessage {
            nashiUnimplemented("NotificationCenter.BaseMessageIdentifier.init()")
        }

        public init() where MessageType: AsyncMessage {
            nashiUnimplemented("NotificationCenter.BaseMessageIdentifier.init()")
        }
    }

    public struct ObservationToken: Hashable, Sendable {}
}

@available(iOS 26.0, *)
extension NotificationCenter.MainActorMessage {
    public static var name: Notification.Name {
        nashiUnimplemented("NotificationCenter.MainActorMessage.name")
    }

    @MainActor public static func makeMessage(_ notification: Notification) -> Self? {
        nashiUnimplemented("NotificationCenter.MainActorMessage.makeMessage(_:)")
    }

    @MainActor public static func makeNotification(_ message: Self) -> Notification {
        nashiUnimplemented("NotificationCenter.MainActorMessage.makeNotification(_:)")
    }
}

@available(iOS 26.0, *)
extension NotificationCenter.AsyncMessage {
    public static var name: Notification.Name {
        nashiUnimplemented("NotificationCenter.AsyncMessage.name")
    }

    public static func makeMessage(_ notification: Notification) -> Self? {
        nashiUnimplemented("NotificationCenter.AsyncMessage.makeMessage(_:)")
    }

    public static func makeNotification(_ message: Self) -> Notification {
        nashiUnimplemented("NotificationCenter.AsyncMessage.makeNotification(_:)")
    }
}

// MARK: - Observing on the main actor

@available(iOS 26.0, *)
extension NotificationCenter {
    public func addObserver<Identifier: MessageIdentifier, Message: MainActorMessage>(
        of subject: Message.Subject,
        for identifier: Identifier,
        using observer: @escaping @MainActor (Message) -> Void
    ) -> ObservationToken where Identifier.MessageType == Message, Message.Subject: AnyObject {
        nashiUnimplemented("NotificationCenter.addObserver(of:for:using:)")
    }

    public func addObserver<Identifier: MessageIdentifier, Message: MainActorMessage>(
        of subject: Message.Subject.Type,
        for identifier: Identifier,
        using observer: @escaping @MainActor (Message) -> Void
    ) -> ObservationToken where Identifier.MessageType == Message {
        nashiUnimplemented("NotificationCenter.addObserver(of:for:using:)")
    }

    public func addObserver<Message: MainActorMessage>(
        of subject: Message.Subject? = nil,
        for messageType: Message.Type,
        using observer: @escaping @MainActor (Message) -> Void
    ) -> ObservationToken where Message.Subject: AnyObject {
        nashiUnimplemented("NotificationCenter.addObserver(of:for:using:)")
    }

    @MainActor public func post<Message: MainActorMessage>(_ message: Message, subject: Message.Subject)
    where Message.Subject: AnyObject {
        nashiUnimplemented("NotificationCenter.post(_:subject:)")
    }

    @MainActor public func post<Message: MainActorMessage>(_ message: Message) {
        nashiUnimplemented("NotificationCenter.post(_:)")
    }
}

// MARK: - Observing on an arbitrary isolation

@available(iOS 26.0, *)
extension NotificationCenter {
    public func addObserver<Identifier: MessageIdentifier, Message: AsyncMessage>(
        of subject: Message.Subject,
        for identifier: Identifier,
        using observer: @escaping @Sendable (Message) async -> Void
    ) -> ObservationToken where Identifier.MessageType == Message, Message.Subject: AnyObject {
        nashiUnimplemented("NotificationCenter.addObserver(of:for:using:)")
    }

    public func addObserver<Identifier: MessageIdentifier, Message: AsyncMessage>(
        of subject: Message.Subject.Type,
        for identifier: Identifier,
        using observer: @escaping @Sendable (Message) async -> Void
    ) -> ObservationToken where Identifier.MessageType == Message {
        nashiUnimplemented("NotificationCenter.addObserver(of:for:using:)")
    }

    public func addObserver<Message: AsyncMessage>(
        of subject: Message.Subject? = nil,
        for messageType: Message.Type,
        using observer: @escaping @Sendable (Message) async -> Void
    ) -> ObservationToken where Message.Subject: AnyObject {
        nashiUnimplemented("NotificationCenter.addObserver(of:for:using:)")
    }

    public func post<Message: AsyncMessage>(_ message: Message, subject: Message.Subject)
    where Message.Subject: AnyObject {
        nashiUnimplemented("NotificationCenter.post(_:subject:)")
    }

    public func post<Message: AsyncMessage>(_ message: Message) {
        nashiUnimplemented("NotificationCenter.post(_:)")
    }

    public func messages<Identifier: MessageIdentifier, Message: AsyncMessage>(
        of subject: Message.Subject,
        for identifier: Identifier,
        bufferSize limit: Int = 10
    ) -> some Sendable & AsyncSequence<Message, Never>
    where Identifier.MessageType == Message, Message.Subject: AnyObject {
        return nashiUnimplemented("NotificationCenter.messages(of:for:bufferSize:)",
                                  returning: AsyncStream<Message>.self)
    }

    public func messages<Identifier: MessageIdentifier, Message: AsyncMessage>(
        of subject: Message.Subject.Type,
        for identifier: Identifier,
        bufferSize limit: Int = 10
    ) -> some Sendable & AsyncSequence<Message, Never> where Identifier.MessageType == Message {
        return nashiUnimplemented("NotificationCenter.messages(of:for:bufferSize:)",
                                  returning: AsyncStream<Message>.self)
    }

    public func messages<Message: AsyncMessage>(
        of subject: Message.Subject? = nil,
        for messageType: Message.Type,
        bufferSize limit: Int = 10
    ) -> some Sendable & AsyncSequence<Message, Never> where Message.Subject: AnyObject {
        return nashiUnimplemented("NotificationCenter.messages(of:for:bufferSize:)",
                                  returning: AsyncStream<Message>.self)
    }

    public func removeObserver(_ token: ObservationToken) {
        nashiUnimplemented("NotificationCenter.removeObserver(_:)")
    }
}

/// The form of the trap for a result of an opaque type, which needs a type to stand for it.
private func nashiUnimplemented<Result>(_ api: String, returning: Result.Type,
                                        file: String = #fileID, line: UInt = #line) -> Result {
    NashiRuntime.nashiUnimplemented(api, file: file, line: line)
}

// MARK: - Messages of Foundation

@available(iOS 26.0, *)
extension NotificationCenter.MessageIdentifier
where Self == NotificationCenter.BaseMessageIdentifier<FileManager.UbiquityIdentityDidChangeMessage> {
    public static var ubiquityIdentityDidChange: NotificationCenter.BaseMessageIdentifier<FileManager.UbiquityIdentityDidChangeMessage> {
        nashiUnimplemented("NotificationCenter.MessageIdentifier.ubiquityIdentityDidChange")
    }
}

@available(iOS 26.0, *)
extension NotificationCenter.MessageIdentifier
where Self == NotificationCenter.BaseMessageIdentifier<ProcessInfo.PowerStateDidChangeMessage> {
    public static var powerStateDidChange: NotificationCenter.BaseMessageIdentifier<ProcessInfo.PowerStateDidChangeMessage> {
        nashiUnimplemented("NotificationCenter.MessageIdentifier.powerStateDidChange")
    }
}

@available(iOS 26.0, *)
extension NotificationCenter.MessageIdentifier
where Self == NotificationCenter.BaseMessageIdentifier<ProcessInfo.ThermalStateDidChangeMessage> {
    public static var thermalStateDidChange: NotificationCenter.BaseMessageIdentifier<ProcessInfo.ThermalStateDidChangeMessage> {
        nashiUnimplemented("NotificationCenter.MessageIdentifier.thermalStateDidChange")
    }
}

@available(iOS 26.0, *)
extension FileManager.UbiquityIdentityDidChangeMessage: NotificationCenter.MainActorMessage {
    public typealias Subject = FileManager

    public static var name: Notification.Name {
        nashiUnimplemented("FileManager.UbiquityIdentityDidChangeMessage.name")
    }

    @MainActor public static func makeMessage(_ notification: Notification) -> Self? {
        nashiUnimplemented("FileManager.UbiquityIdentityDidChangeMessage.makeMessage(_:)")
    }

    @MainActor public static func makeNotification(_ message: Self) -> Notification {
        nashiUnimplemented("FileManager.UbiquityIdentityDidChangeMessage.makeNotification(_:)")
    }
}

@available(iOS 26.0, *)
extension ProcessInfo.PowerStateDidChangeMessage: NotificationCenter.AsyncMessage {
    public typealias Subject = ProcessInfo

    public static var name: Notification.Name {
        nashiUnimplemented("ProcessInfo.PowerStateDidChangeMessage.name")
    }

    public static func makeMessage(_ notification: Notification) -> Self? {
        nashiUnimplemented("ProcessInfo.PowerStateDidChangeMessage.makeMessage(_:)")
    }

    public static func makeNotification(_ message: Self) -> Notification {
        nashiUnimplemented("ProcessInfo.PowerStateDidChangeMessage.makeNotification(_:)")
    }
}

@available(iOS 26.0, *)
extension ProcessInfo.ThermalStateDidChangeMessage: NotificationCenter.AsyncMessage {
    public typealias Subject = ProcessInfo

    public static var name: Notification.Name {
        nashiUnimplemented("ProcessInfo.ThermalStateDidChangeMessage.name")
    }

    public static func makeMessage(_ notification: Notification) -> Self? {
        nashiUnimplemented("ProcessInfo.ThermalStateDidChangeMessage.makeMessage(_:)")
    }

    public static func makeNotification(_ message: Self) -> Notification {
        nashiUnimplemented("ProcessInfo.ThermalStateDidChangeMessage.makeNotification(_:)")
    }
}
