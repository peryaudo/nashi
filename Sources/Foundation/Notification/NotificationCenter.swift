// SPDX-License-Identifier: Apache-2.0
// The notification center, declared from
// https://developer.apple.com/documentation/foundation/notificationcenter and the pages of
// its members (docs/spec/Foundation/NotificationCenter.md). The selectors are those of the
// Objective-C side of the same pages; the member whose signature names a dictionary has none
// yet, since the type converts to no Objective-C class. The result of the block-based
// registration may be discarded, as the result of every method that Swift imports from
// Objective-C may.
//
// A center holds its registrations in the order they were made. A post takes those the
// notification meets, in that order, and calls each that is still registered when its turn
// comes; the simulator decides each of these points (the memo's "Oracle answers"). A
// block-based registration holds its center until it is removed; the center holds neither the
// observer of a selector-based registration nor the sender a registration is filtered by.
// Direct observers run first. The post waits for deliveries on other queues (Q1–Q8).

import ObjectiveC
import FoundationEssentials
import Glibc

/// Guards the registrations of every center and the state of every token. No block, no method
/// of an observer, no load of a weak reference and no release of what a caller handed in runs
/// while it is held.
internal enum NotificationLock {
    private static let mutex: UnsafeMutablePointer<pthread_mutex_t> = {
        let mutex = UnsafeMutablePointer<pthread_mutex_t>.allocate(capacity: 1)
        pthread_mutex_init(mutex, nil)
        return mutex
    }()

    static func held<Result>(_ body: () -> Result) -> Result {
        pthread_mutex_lock(mutex)
        defer { pthread_mutex_unlock(mutex) }
        return body()
    }
}

/// What a block-based registration returns. It holds its center and its block until the
/// registration is removed, which any center does when handed the token.
internal final class NotificationBlockObserver: NSObject, @unchecked Sendable {
    fileprivate var center: NotificationCenter?
    fileprivate var block: (@Sendable (Notification) -> Void)?

    fileprivate init(center: NotificationCenter?, block: @escaping @Sendable (Notification) -> Void) {
        self.center = center
        self.block = block
        super.init()
    }

    /// A removal clears the block, including for an operation still waiting to run.
    fileprivate func receive(_ notification: NSNotification) {
        if let block = NotificationLock.held({ self.block }) {
            block(Notification._unconditionallyBridgeFromObjectiveC(notification))
        }
    }
}

internal final class NotificationRegistration {
    enum Receiver {
        case block(NotificationBlockObserver, OperationQueue?)
        case method(Selector)
    }

    let name: String?
    let receiver: Receiver
    /// The observer of a selector-based registration; nil once that object is gone.
    weak var observer: AnyObject?
    let hasSender: Bool
    /// The sender the registration is filtered by; nil once that object is gone.
    weak var sender: AnyObject?
    /// The sender as a value, when it is one that iOS holds in the pointer.
    let senderValue: PointerHeldValue?
    /// P17: a Swift string can outlive the temporary wrapper made for registration.
    private let stringStorage: String?
    var isRegistered = true

    init(name: NSNotification.Name?, sender: Any?, receiver: Receiver, observer: AnyObject?) {
        self.name = name?.rawValue
        self.receiver = receiver
        self.observer = observer
        let object = sender.map { $0 as AnyObject }
        hasSender = object != nil
        self.sender = object
        senderValue = object.flatMap { PointerHeldValue($0) }
        // When the string storage itself is the bridged object, keep only the weak reference.
        if senderValue == nil, let sender, type(of: sender) == String.self,
           object !== (sender as AnyObject) {
            stringStorage = sender as? String
        } else {
            stringStorage = nil
        }
    }

    /// Whether the registration was made with this sender.
    func isFiltered(by object: AnyObject) -> Bool {
        guard hasSender else {
            return false
        }
        if let senderValue {
            return senderValue == PointerHeldValue(object)
        }
        if let stringStorage {
            return sharesStringStorage(stringStorage, object)
        }
        guard let sender else { return false }
        return sender === object || sharesStringStorage(sender, object)
    }

    func receives(name posted: String, sender object: AnyObject?) -> Bool {
        if let name, !isSameName(name, posted) {
            return false
        }
        return !hasSender || (object.map { isFiltered(by: $0) } ?? false)
    }

    /// Whether the observer of a selector-based registration is gone.
    var isAbandoned: Bool {
        if case .method = receiver {
            return observer == nil
        }
        return false
    }
}

@objc(NSNotificationCenter)
open class NotificationCenter: NSObject, @unchecked Sendable {
    // Read and written with NotificationLock held.
    private var registrations: [NotificationRegistration] = []
    /// How many registrations this center has made.
    private var registrationCount = 0

    /// Returns the number of the registration on this center, from 1. Call with the lock held.
    private func append(_ registration: NotificationRegistration) -> Int {
        registrations.append(registration)
        registrationCount += 1
        return registrationCount
    }

    /// Ends the given registrations, which are released by the caller after the lock is.
    private func remove(_ ended: [NotificationRegistration]) {
        guard !ended.isEmpty else {
            return
        }
        let identities = Set(ended.map(ObjectIdentifier.init))
        NotificationLock.held {
            registrations.removeAll { identities.contains(ObjectIdentifier($0)) }
            for registration in ended {
                registration.isRegistered = false
            }
        }
    }

    /// A registration for typed messages. Unlike a block-based one it does not hold its
    /// center; `removeMessageRegistration` ends it.
    internal func addMessageRegistration(
        name: NSNotification.Name, sender: Any?, block: @escaping @Sendable (Notification) -> Void
    ) -> (number: Int, registration: NotificationRegistration) {
        let receiver = NotificationBlockObserver(center: nil, block: block)
        let registration = NotificationRegistration(name: name, sender: sender,
                                                    receiver: .block(receiver, nil), observer: nil)
        let number = NotificationLock.held { append(registration) }
        return (number, registration)
    }

    internal func removeMessageRegistration(_ registration: NotificationRegistration) {
        guard case .block(let receiver, _) = registration.receiver else {
            return
        }
        let block = NotificationLock.held {
            defer { receiver.block = nil }
            return receiver.block
        }
        remove([registration])
        withExtendedLifetime(block) {}
    }

    private static let defaultCenter = NotificationCenter()

    @objc(defaultCenter)
    open class var `default`: NotificationCenter { defaultCenter }

    @objc(addObserverForName:object:queue:usingBlock:)
    @discardableResult
    open func addObserver(forName name: NSNotification.Name?, object obj: Any?, queue: OperationQueue?, using block: @escaping @Sendable (Notification) -> Void) -> any NSObjectProtocol {
        let token = NotificationBlockObserver(center: self, block: block)
        let registration = NotificationRegistration(name: name, sender: obj, receiver: .block(token, queue), observer: nil)
        NotificationLock.held { _ = append(registration) }
        return token
    }

    @objc(addObserver:selector:name:object:)
    open func addObserver(_ observer: Any, selector aSelector: Selector, name aName: NSNotification.Name?, object anObject: Any?) {
        let registration = NotificationRegistration(name: aName, sender: anObject, receiver: .method(aSelector), observer: observer as AnyObject)
        NotificationLock.held { _ = append(registration) }
    }

    /// The token of a block-based registration ends that registration, on whichever center it
    /// was made and whatever the name and the object are. Any other observer loses its
    /// registrations on this center that were made with the name, if one is given, and with
    /// the object, if one is given.
    @objc(removeObserver:name:object:)
    open func removeObserver(_ observer: Any, name aName: NSNotification.Name?, object anObject: Any?) {
        let observer = observer as AnyObject
        if let token = observer as? NotificationBlockObserver {
            // What the token held is released when this method returns, after the lock is.
            let (center, block) = NotificationLock.held {
                defer { (token.center, token.block) = (nil, nil) }
                return (token.center, token.block)
            }
            if let center {
                center.remove(NotificationLock.held { center.registrations }.filter { registration in
                    guard case .block(let made, _) = registration.receiver else {
                        return false
                    }
                    return made === token
                })
            }
            withExtendedLifetime(block) {}
            return
        }
        let object = anObject.map { $0 as AnyObject }
        let ended = NotificationLock.held { registrations }.filter { registration in
            registration.observer === observer
                && (aName.map { name in registration.name.map { isSameName($0, name.rawValue) } ?? false } ?? true)
                && (object.map { registration.isFiltered(by: $0) } ?? true)
        }
        remove(ended)
    }

    @objc(removeObserver:)
    open func removeObserver(_ observer: Any) {
        removeObserver(observer, name: nil, object: nil)
    }

    /// Objective-C hands this method an object, and so does every Swift caller: the call is
    /// dynamic, so the compiler passes a notification written `object as Notification` as that
    /// very object. The observers receive it.
    @objc(postNotification:)
    dynamic open func post(_ notification: Notification) {
        deliver(notification.reference ?? notification._bridgeToObjectiveC())
    }

    open func post(name aName: NSNotification.Name, object anObject: Any?, userInfo aUserInfo: [AnyHashable: Any]? = nil) {
        deliver(NSNotification(name: aName, object: anObject, userInfo: aUserInfo))
    }

    @objc(postNotificationName:object:)
    open func post(name aName: NSNotification.Name, object anObject: Any?) {
        deliver(NSNotification(name: aName, object: anObject, userInfo: nil))
    }

    /// Snapshot before matching so that weak loads and callbacks can reenter the center.
    /// Check membership again at delivery, since an earlier observer may remove a later one.
    private func deliver(_ notification: NSNotification) {
        let name = notification.name.rawValue
        let sender = notification.object.map { $0 as AnyObject }
        var abandoned: [NotificationRegistration] = []
        var receiving: [NotificationRegistration] = []
        for registration in NotificationLock.held({ registrations }) {
            if registration.isAbandoned {
                abandoned.append(registration)
            } else if registration.receives(name: name, sender: sender) {
                receiving.append(registration)
            }
        }
        remove(abandoned)
        var pending: [(NotificationBlockObserver, OperationQueue)] = []
        for registration in receiving {
            switch registration.receiver {
            case .block(let token, let queue):
                if let queue, queue !== OperationQueue.current {
                    pending.append((token, queue))
                } else {
                    token.receive(notification)
                }
            case .method(let selector):
                if let observer = registration.observer, NotificationLock.held({ registration.isRegistered }) {
                    _ = observer.perform(selector, with: notification)
                }
            }
        }

        // Q6: finish direct delivery first. Wait only for this post's operations (D10).
        nonisolated(unsafe) let posted = notification
        var deliveries: [BlockOperation] = []
        for (token, queue) in pending {
            guard NotificationLock.held({ token.block != nil }) else { continue }
            let delivery = BlockOperation { token.receive(posted) }
            deliveries.append(delivery)
            queue.addOperation(delivery)
        }
        for delivery in deliveries {
            delivery.waitUntilFinished()
        }
    }
}
