// SPDX-License-Identifier: Apache-2.0
// The typed messages of a notification center (docs/spec/Foundation/NotificationCenterMessages.md):
// https://developer.apple.com/documentation/foundation/notification-center-messages and the
// pages of the members. The delivery, the bridge to `Notification`, the token and the
// sequence are those of swift-foundation's NotificationCenter sources (the memo's [OSS]),
// where the simulator agrees (the memo's "Oracle answers").

import FoundationEssentials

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
        public init() where MessageType: MainActorMessage {}

        public init() where MessageType: AsyncMessage {}
    }

    /// Copies share one observation. Tokens are equal when their centers gave them the same
    /// number, on whichever center.
    public struct ObservationToken: Hashable, Sendable {
        fileprivate let observation: MessageObservation
    }
}

/// One registration of a typed message, ended when the last token of it is released.
private final class MessageObservation: Hashable, @unchecked Sendable {
    weak var center: NotificationCenter?
    let number: Int
    private let registration: NotificationRegistration

    init(center: NotificationCenter, number: Int, registration: NotificationRegistration) {
        self.center = center
        self.number = number
        self.registration = registration
    }

    static func == (left: MessageObservation, right: MessageObservation) -> Bool {
        left.number == right.number
    }

    func hash(into hasher: inout Hasher) {
        hasher.combine(number)
    }

    func end() {
        center?.removeMessageRegistration(registration)
    }

    deinit {
        end()
    }
}

/// The key of the entry of `userInfo` that carries a posted message.
private struct PostedMessageKey: Hashable {}

@available(iOS 26.0, *)
extension NotificationCenter {
    private func observe(
        _ name: Notification.Name, sender: Any?, block: @escaping @Sendable (Notification) -> Void
    ) -> ObservationToken {
        let (number, registration) = addMessageRegistration(name: name, sender: sender, block: block)
        return ObservationToken(observation: MessageObservation(center: self, number: number,
                                                                registration: registration))
    }

    private func observeOnMainActor<Message: MainActorMessage>(
        _ type: Message.Type, sender: Any?, using observer: @escaping @MainActor (Message) -> Void
    ) -> ObservationToken {
        observe(Message.name, sender: sender) { notification in
            nonisolated(unsafe) let notification = notification
            MainActor.assumeIsolated {
                if let message = notification.userInfo?[PostedMessageKey()] as? Message
                    ?? Message.makeMessage(notification) {
                    observer(message)
                }
            }
        }
    }

    /// The message a notification carries, or the one its type makes of it.
    fileprivate static func message<Message: AsyncMessage>(
        _ type: Message.Type, from notification: Notification
    ) -> Message? {
        notification.userInfo?[PostedMessageKey()] as? Message ?? Message.makeMessage(notification)
    }

    private func observeAsync<Message: AsyncMessage>(
        _ type: Message.Type, sender: Any?,
        using observer: @escaping @Sendable (Message) async -> Void
    ) -> ObservationToken {
        observe(Message.name, sender: sender) { notification in
            if let message = NotificationCenter.message(Message.self, from: notification) {
                Task.detached { await observer(message) }
            }
        }
    }

    private func post(_ message: Any, as made: Notification, name: Notification.Name, subject: Any?) {
        var notification = made
        notification.name = name
        notification.object = subject
        var userInfo = notification.userInfo ?? [:]
        userInfo[PostedMessageKey()] = message
        notification.userInfo = userInfo
        post(notification)
    }
}

/// The messages of one subject, or of any. Each iterator is one observation, which keeps
/// the newest messages that no call of `next` waits for.
private struct MessageSequence<Message: NotificationCenter.AsyncMessage>: AsyncSequence, Sendable {
    /// The subject, held weakly.
    private final class Subject: @unchecked Sendable {
        weak var object: AnyObject?
        init(_ object: AnyObject) { self.object = object }
    }

    private let center: NotificationCenter
    private let subject: Subject?
    private let limit: Int

    init(center: NotificationCenter, subject: AnyObject?, limit: Int) {
        self.center = center
        self.subject = subject.map { Subject($0) }
        self.limit = limit
    }

    struct Iterator: AsyncIteratorProtocol {
        var base: AsyncStream<Message>.Iterator
        let token: NotificationCenter.ObservationToken?

        mutating func next() async -> Message? {
            await base.next()
        }

        mutating func next(isolation actor: isolated (any Actor)?) async -> Message? {
            await base.next(isolation: actor)
        }
    }

    func makeAsyncIterator() -> Iterator {
        let (stream, continuation) = AsyncStream.makeStream(
            of: Message.self, bufferingPolicy: .bufferingNewest(limit))
        var token: NotificationCenter.ObservationToken?
        // A subject that was named and is gone posts nothing more.
        let sender = subject?.object
        if subject == nil || sender != nil {
            token = center.observeSequence(Message.self, sender: sender, into: continuation)
        }
        return Iterator(base: stream.makeAsyncIterator(), token: token)
    }
}

@available(iOS 26.0, *)
extension NotificationCenter {
    fileprivate func observeSequence<Message: AsyncMessage>(
        _ type: Message.Type, sender: AnyObject?, into continuation: AsyncStream<Message>.Continuation
    ) -> ObservationToken {
        let token = observe(Message.name, sender: sender) { notification in
            if let message = NotificationCenter.message(Message.self, from: notification) {
                continuation.yield(message)
            }
        }
        // Cancellation of a waiting `next` ends the stream, and with it the observation.
        continuation.onTermination = { [weak observation = token.observation] _ in observation?.end() }
        return token
    }
}

@available(iOS 26.0, *)
extension NotificationCenter.MainActorMessage {
    public static var name: Notification.Name {
        Notification.Name(String(reflecting: Self.self))
    }

    @MainActor public static func makeMessage(_ notification: Notification) -> Self? {
        // https://developer.apple.com/documentation/foundation/notificationcenter/mainactormessage/makemessage(_:)
        nil
    }

    @MainActor public static func makeNotification(_ message: Self) -> Notification {
        Notification(name: name)
    }
}

@available(iOS 26.0, *)
extension NotificationCenter.AsyncMessage {
    public static var name: Notification.Name {
        Notification.Name(String(reflecting: Self.self))
    }

    public static func makeMessage(_ notification: Notification) -> Self? {
        // https://developer.apple.com/documentation/foundation/notificationcenter/asyncmessage/makemessage(_:)
        nil
    }

    public static func makeNotification(_ message: Self) -> Notification {
        Notification(name: name)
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
        observeOnMainActor(Message.self, sender: subject, using: observer)
    }

    public func addObserver<Identifier: MessageIdentifier, Message: MainActorMessage>(
        of subject: Message.Subject.Type,
        for identifier: Identifier,
        using observer: @escaping @MainActor (Message) -> Void
    ) -> ObservationToken where Identifier.MessageType == Message {
        observeOnMainActor(Message.self, sender: nil, using: observer)
    }

    public func addObserver<Message: MainActorMessage>(
        of subject: Message.Subject? = nil,
        for messageType: Message.Type,
        using observer: @escaping @MainActor (Message) -> Void
    ) -> ObservationToken where Message.Subject: AnyObject {
        observeOnMainActor(Message.self, sender: subject, using: observer)
    }

    @MainActor public func post<Message: MainActorMessage>(_ message: Message, subject: Message.Subject)
    where Message.Subject: AnyObject {
        post(message, as: Message.makeNotification(message), name: Message.name, subject: subject)
    }

    @MainActor public func post<Message: MainActorMessage>(_ message: Message) {
        post(message, as: Message.makeNotification(message), name: Message.name, subject: nil)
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
        observeAsync(Message.self, sender: subject, using: observer)
    }

    public func addObserver<Identifier: MessageIdentifier, Message: AsyncMessage>(
        of subject: Message.Subject.Type,
        for identifier: Identifier,
        using observer: @escaping @Sendable (Message) async -> Void
    ) -> ObservationToken where Identifier.MessageType == Message {
        observeAsync(Message.self, sender: nil, using: observer)
    }

    public func addObserver<Message: AsyncMessage>(
        of subject: Message.Subject? = nil,
        for messageType: Message.Type,
        using observer: @escaping @Sendable (Message) async -> Void
    ) -> ObservationToken where Message.Subject: AnyObject {
        observeAsync(Message.self, sender: subject, using: observer)
    }

    public func post<Message: AsyncMessage>(_ message: Message, subject: Message.Subject)
    where Message.Subject: AnyObject {
        post(message, as: Message.makeNotification(message), name: Message.name, subject: subject)
    }

    public func post<Message: AsyncMessage>(_ message: Message) {
        post(message, as: Message.makeNotification(message), name: Message.name, subject: nil)
    }

    public func messages<Identifier: MessageIdentifier, Message: AsyncMessage>(
        of subject: Message.Subject,
        for identifier: Identifier,
        bufferSize limit: Int = 10
    ) -> some Sendable & AsyncSequence<Message, Never>
    where Identifier.MessageType == Message, Message.Subject: AnyObject {
        MessageSequence<Message>(center: self, subject: subject, limit: limit)
    }

    public func messages<Identifier: MessageIdentifier, Message: AsyncMessage>(
        of subject: Message.Subject.Type,
        for identifier: Identifier,
        bufferSize limit: Int = 10
    ) -> some Sendable & AsyncSequence<Message, Never> where Identifier.MessageType == Message {
        MessageSequence<Message>(center: self, subject: nil, limit: limit)
    }

    public func messages<Message: AsyncMessage>(
        of subject: Message.Subject? = nil,
        for messageType: Message.Type,
        bufferSize limit: Int = 10
    ) -> some Sendable & AsyncSequence<Message, Never> where Message.Subject: AnyObject {
        MessageSequence<Message>(center: self, subject: subject, limit: limit)
    }

    /// Does nothing to the observation of another center's token.
    public func removeObserver(_ token: ObservationToken) {
        if token.observation.center === self {
            token.observation.end()
        }
    }
}

// MARK: - Messages of Foundation

@available(iOS 26.0, *)
extension NotificationCenter.MessageIdentifier
where Self == NotificationCenter.BaseMessageIdentifier<FileManager.UbiquityIdentityDidChangeMessage> {
    public static var ubiquityIdentityDidChange: NotificationCenter.BaseMessageIdentifier<FileManager.UbiquityIdentityDidChangeMessage> {
        .init()
    }
}

@available(iOS 26.0, *)
extension NotificationCenter.MessageIdentifier
where Self == NotificationCenter.BaseMessageIdentifier<ProcessInfo.PowerStateDidChangeMessage> {
    public static var powerStateDidChange: NotificationCenter.BaseMessageIdentifier<ProcessInfo.PowerStateDidChangeMessage> {
        .init()
    }
}

@available(iOS 26.0, *)
extension NotificationCenter.MessageIdentifier
where Self == NotificationCenter.BaseMessageIdentifier<ProcessInfo.ThermalStateDidChangeMessage> {
    public static var thermalStateDidChange: NotificationCenter.BaseMessageIdentifier<ProcessInfo.ThermalStateDidChangeMessage> {
        .init()
    }
}

@available(iOS 26.0, *)
extension FileManager.UbiquityIdentityDidChangeMessage: NotificationCenter.MainActorMessage {
    public typealias Subject = FileManager

    public static var name: Notification.Name {
        Notification.Name("NSUbiquityIdentityDidChangeNotification")
    }

    @MainActor public static func makeMessage(_ notification: Notification) -> Self? {
        Self()
    }

    @MainActor public static func makeNotification(_ message: Self) -> Notification {
        Notification(name: name)
    }
}

@available(iOS 26.0, *)
extension ProcessInfo.PowerStateDidChangeMessage: NotificationCenter.AsyncMessage {
    public typealias Subject = ProcessInfo

    public static var name: Notification.Name {
        .NSProcessInfoPowerStateDidChange
    }

    public static func makeMessage(_ notification: Notification) -> Self? {
        Self()
    }

    public static func makeNotification(_ message: Self) -> Notification {
        Notification(name: name)
    }
}

@available(iOS 26.0, *)
extension ProcessInfo.ThermalStateDidChangeMessage: NotificationCenter.AsyncMessage {
    public typealias Subject = ProcessInfo

    public static var name: Notification.Name {
        ProcessInfo.thermalStateDidChangeNotification
    }

    public static func makeMessage(_ notification: Notification) -> Self? {
        Self()
    }

    public static func makeNotification(_ message: Self) -> Notification {
        Notification(name: name)
    }
}
