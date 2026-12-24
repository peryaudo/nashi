// SPDX-License-Identifier: Apache-2.0

// Requests, authorization, delivery and the delegate's calls of
// docs/spec/UserNotifications/LocalNotifications.md.
import Foundation
internal import Dispatch
internal import NashiRuntime

/// The center's state. Everything mutable is touched on the center's serial queue only.
final class LocalNotificationService: @unchecked Sendable {
    static let shared = LocalNotificationService()

    private struct Scheduled {
        let request: UNNotificationRequest
        /// Nil for a repeating request with no next date: it stays pending and never fires.
        var due: Date?
    }

    private let queue = UNUserNotificationCenter.responseQueue
    private let session = LocalNotificationSession()
    private nonisolated(unsafe) weak var center: UNUserNotificationCenter?
    private var scheduled: [Scheduled] = []
    private var listed: [UNNotification] = []
    private var tappable: [String: UNNotification] = [:]
    private var waiting: [@Sendable (Bool, (any Error)?) -> Void] = []
    private var waitingOptions: UInt = 0
    private var decision = LocalNotificationSession.Decision(status: .notDetermined, options: 0)
    private var timer: (any DispatchSourceTimer)?
    private var clockItem: UInt64?
    /// Due in the foreground and not yet given to the delegate, in order of delivery.
    private var backlog: [UNNotification] = []
    private var isPresenting = false
    /// Deliveries whose presentation is not yet settled.
    private let presenting = DispatchGroup()

    func start(_ center: UNUserNotificationCenter) {
        self.center = center
        session?.serve { command, identifier, reply in
            self.queue.async { self.handle(command, identifier, reply) }
        }
    }

    /// The clock of `Date()`, which in a session of `nashi run` is the session's.
    func now() -> Date {
        Date()
    }

    // MARK: Authorization

    private func current() -> LocalNotificationSession.Decision {
        if let stored = session?.storedDecision() { decision = stored }
        if let grant = session?.answer(), decision.status != .notDetermined || !waiting.isEmpty {
            SessionClock.shared?.openWindow()
            if decision.status == .notDetermined { decision.options = waitingOptions }
            decision.status = grant ? .authorized : .denied
            session?.store(decision)
            session?.consumeAnswer()
            for handler in waiting {
                queue.async { handler(grant, nil) }
            }
            waiting = []
            waitingOptions = 0
        }
        return decision
    }

    func requestAuthorization(_ options: UNAuthorizationOptions, _ handler: @escaping @Sendable (Bool, (any Error)?) -> Void) {
        queue.async { [self] in
            if options.isEmpty { return handler(false, nil) }
            guard options.rawValue >> 9 == 0 else {
                nashiUnimplemented("UNUserNotificationCenter.requestAuthorization(options:completionHandler:): unrecognized options")
            }
            let provisional = options.contains(.provisional)
            switch current().status {
            case .notDetermined where provisional:
                decision = .init(status: .provisional, options: options.rawValue)
                session?.store(decision)
                handler(true, nil)
            case .notDetermined:
                waiting.append(handler)
                waitingOptions |= options.rawValue
                _ = current()
            case .provisional where !provisional:
                nashiUnimplemented("UNUserNotificationCenter.requestAuthorization(options:completionHandler:): asking after provisional authorization")
            case .denied:
                handler(false, nil)
            default:
                handler(true, nil)
            }
        }
    }

    /// Nil while the app is as freshly installed. Called on the queue.
    func settings() -> UNNotificationSettings? {
        let decision = current()
        if decision.status == .notDetermined { return nil }
        return DecidedNotificationSettings(status: decision.status, options: .init(rawValue: decision.options))
    }

    // MARK: Requests

    func add(_ request: UNNotificationRequest, _ handler: (@Sendable ((any Error)?) -> Void)?) {
        precondition(request.content.userInfo.allSatisfy { isEncodable($0.key.base) && isEncodable($0.value) },
                     "UNUserNotificationCenter.add(_:withCompletionHandler:): userInfo holds an object that cannot be securely encoded")
        nonisolated(unsafe) let request = request
        queue.async { [self] in
            // The oracle lists nothing after an empty identifier was added (memo, Q-A2).
            if !request.identifier.isEmpty {
                let now = now()
                scheduled.removeAll { $0.request.identifier == request.identifier }
                let due = request.trigger.map({ $0.date(after: now) }) ?? now
                if due != nil || request.trigger?.repeats == true {
                    scheduled.append(Scheduled(request: request, due: due))
                }
            }
            handler?(nil)
            deliverDue()
        }
    }

    nonisolated(nonsending) func add(_ request: UNNotificationRequest) async {
        await withCheckedContinuation { continuation in
            add(request) { _ in continuation.resume() }
        }
    }

    func pending(_ handler: @escaping @Sendable ([UNNotificationRequest]) -> Void) {
        queue.async { [self] in
            deliverDue()
            handler(scheduled.map(\.request))
        }
    }

    nonisolated(nonsending) func pending() async -> [UNNotificationRequest] {
        await withCheckedContinuation { continuation in
            pending {
                nonisolated(unsafe) let requests = $0
                continuation.resume(returning: requests)
            }
        }
    }

    func removePending(_ identifiers: [String]?) {
        queue.async { [self] in
            scheduled.removeAll { identifiers?.contains($0.request.identifier) ?? true }
            arm()
        }
    }

    func delivered(_ handler: @escaping @Sendable ([UNNotification]) -> Void) {
        queue.async { [self] in
            deliverDue()
            handler(listed)
        }
    }

    nonisolated(nonsending) func delivered() async -> [UNNotification] {
        await withCheckedContinuation { continuation in
            delivered {
                nonisolated(unsafe) let notifications = $0
                continuation.resume(returning: notifications)
            }
        }
    }

    func removeDelivered(_ identifiers: [String]?) {
        queue.async { [self] in
            listed.removeAll { identifiers?.contains($0.request.identifier) ?? true }
            tappable = tappable.filter { !(identifiers?.contains($0.key) ?? true) }
        }
    }

    private func isEncodable(_ value: Any) -> Bool {
        if let array = value as? [Any] { return array.allSatisfy(isEncodable) }
        if let dictionary = value as? [AnyHashable: Any] {
            return dictionary.allSatisfy { isEncodable($0.key.base) && isEncodable($0.value) }
        }
        if let set = value as? Set<AnyHashable> { return set.allSatisfy { isEncodable($0.base) } }
        return (type(of: value as AnyObject) as? any NSSecureCoding.Type)?.supportsSecureCoding ?? false
    }

    // MARK: Delivery

    private func deliverDue() {
        let now = now()
        while let (index, due) = scheduled.indices
                .compactMap({ index in scheduled[index].due.map { (index, $0) } })
                .filter({ $0.1 <= now })
                .min(by: { $0.1 < $1.1 }) {
            let request = scheduled[index].request
            if let trigger = request.trigger, trigger.repeats {
                scheduled[index].due = trigger.date(after: due).flatMap { $0 > due ? $0 : nil }
            } else {
                scheduled.remove(at: index)
            }
            deliver(UNNotification(date: due, request: request))
        }
        arm()
    }

    /// Wakes at the earliest due time.
    private func arm() {
        if let clock = SessionClock.shared {
            if let clockItem { clock.cancel(clockItem) }
            clockItem = nil
            guard let due = scheduled.compactMap(\.due).min() else { return }
            let seconds = min(max(due.timeIntervalSince(now()), 0), 366 * 86_400)
            clockItem = clock.schedule(after: Int64((seconds * 1.0e9).rounded(.up))) { [self] in
                queue.async { [self] in deliverDue() }
            }
            return
        }
        timer?.cancel()
        timer = nil
        guard let due = scheduled.compactMap(\.due).min() else { return }
        let source = DispatchSource.makeTimerSource(queue: queue)
        // A long wait is taken in parts, so any date is in the timer's range.
        source.schedule(deadline: .now() + min(max(due.timeIntervalSince(now()), 0), 3600))
        source.setEventHandler { [self] in deliverDue() }
        source.resume()
        timer = source
    }

    private func list(_ notification: UNNotification) {
        let identifier = notification.request.identifier
        listed.removeAll { $0.request.identifier == identifier }
        listed.append(notification)
    }

    private func deliver(_ notification: UNNotification) {
        if current().status == .denied { return }
        if ApplicationPresence.isInBackground {
            list(notification)
            tappable[notification.request.identifier] = notification
            return
        }
        presenting.enter()
        backlog.append(notification)
        presentNext()
    }

    /// One at a time, so the calls and the delivered list keep the order of delivery.
    private func presentNext() {
        guard !isPresenting, !backlog.isEmpty else { return }
        isPresenting = true
        nonisolated(unsafe) let notification = backlog.removeFirst()
        DispatchQueue.main.async { [self] in
            MainActor.assumeIsolated { present(notification) }
        }
    }

    @MainActor
    private func present(_ notification: UNNotification) {
        nonisolated(unsafe) let notification = notification
        let settle = Once { [self] (options: UNNotificationPresentationOptions?) in
            queue.async { [self] in
                // Without a delegate nothing is listed, but what the system shows can be tapped.
                if options.map({ !$0.isDisjoint(with: [.list, .banner, .alertBit]) }) ?? true {
                    tappable[notification.request.identifier] = notification
                }
                if let options, !options.isDisjoint(with: [.list, .banner, .alertBit]) { list(notification) }
                isPresenting = false
                presentNext()
                presenting.leave()
            }
        }
        guard let center, let delegate = center.delegate else { return settle(nil) }
        // Either spelling of a requirement conforms (ADR-0268); the completion form is asked first.
        if delegate.userNotificationCenter?(center, willPresent: notification, withCompletionHandler: { settle($0) }) != nil {
            return
        }
        let target: AnyObject = delegate
        if target.present?(center, notification, completionHandler: { settle($0) }) == nil {
            settle([])
        }
    }

    // MARK: The session's commands

    private func handle(_ command: LocalNotificationSession.Command, _ identifier: String,
                        _ reply: @escaping @Sendable (String?) -> Void) {
        switch command {
        case .sync:
            _ = current()
            deliverDue()
            presenting.notify(queue: queue) { reply(nil) }
        case .find:
            reply(tappable[identifier] == nil ? "no notification to tap with identifier \(identifier)" : nil)
        case .tap:
            guard let notification = tappable[identifier] else {
                return reply("no notification to tap with identifier \(identifier)")
            }
            SessionClock.shared?.openWindow()
            nonisolated(unsafe) let response = UNNotificationResponse(
                actionIdentifier: UNNotificationDefaultActionIdentifier, notification: notification)
            DispatchQueue.main.async { [self] in
                MainActor.assumeIsolated { respond(response, reply) }
            }
        }
    }

    @MainActor
    private func respond(_ response: UNNotificationResponse, _ reply: @escaping @Sendable (String?) -> Void) {
        let settle = Once { (_: Void) in reply(nil) }
        guard let center, let delegate = center.delegate else { return settle(()) }
        if delegate.userNotificationCenter?(center, didReceive: response, withCompletionHandler: { settle(()) }) != nil {
            return
        }
        let target: AnyObject = delegate
        if target.receive?(center, response, completionHandler: { settle(()) }) == nil {
            settle(())
        }
    }
}

/// The `async` requirements under the selectors the delegate protocol gives them, with the
/// completion handler they have there (ADR-0268).
@objc private protocol AsyncDelegateForms {
    @objc(userNotificationCenter:willPresent:completionHandler:)
    optional func present(_ center: UNUserNotificationCenter, _ notification: UNNotification,
                          completionHandler: @escaping @Sendable (UNNotificationPresentationOptions) -> Void)

    @objc(userNotificationCenter:didReceive:completionHandler:)
    optional func receive(_ center: UNUserNotificationCenter, _ response: UNNotificationResponse,
                          completionHandler: @escaping @Sendable () -> Void)
}

private extension UNNotificationPresentationOptions {
    /// `alert` without its deprecation warning.
    static var alertBit: Self { Self(rawValue: 1 << 2) }
}

/// Runs its body for the first call only.
private final class Once<Value>: @unchecked Sendable {
    private let lock = NSLock()
    private var body: ((Value) -> Void)?

    init(_ body: @escaping (Value) -> Void) { self.body = body }

    func callAsFunction(_ value: Value) {
        lock.lock()
        let first = body
        body = nil
        lock.unlock()
        first?(value)
    }
}

/// The settings once a request or the person has decided. Every property the memo gives
/// no value for traps.
private final class DecidedNotificationSettings: UNNotificationSettings {
    private let status: UNAuthorizationStatus
    private let options: UNAuthorizationOptions

    init(status: UNAuthorizationStatus, options: UNAuthorizationOptions) {
        (self.status, self.options) = (status, options)
        super.init(fresh: ())
    }

    required init?(coder: NSCoder) {
        nashiUnimplemented("UNNotificationSettings.init(coder:)")
    }

    override var authorizationStatus: UNAuthorizationStatus { status }
    override var providesAppNotificationSettings: Bool { options.contains(.providesAppNotificationSettings) }

    private func asked(_ option: UNAuthorizationOptions, _ name: String) -> UNNotificationSetting {
        if !options.contains(option) { return .notSupported }
        switch status {
        case .authorized: return .enabled
        case .denied: return .disabled
        default: nashiUnimplemented(name)
        }
    }

    private func unasked(_ option: UNAuthorizationOptions, _ name: String) -> UNNotificationSetting {
        if options.contains(option) { nashiUnimplemented(name) }
        return .notSupported
    }

    override var alertSetting: UNNotificationSetting { asked(.alert, "UNNotificationSettings.alertSetting") }
    override var badgeSetting: UNNotificationSetting { asked(.badge, "UNNotificationSettings.badgeSetting") }
    override var soundSetting: UNNotificationSetting { asked(.sound, "UNNotificationSettings.soundSetting") }
    override var carPlaySetting: UNNotificationSetting { unasked(.carPlay, "UNNotificationSettings.carPlaySetting") }
    override var criticalAlertSetting: UNNotificationSetting { .notSupported }
    override var announcementSetting: UNNotificationSetting {
        unasked(.init(rawValue: 1 << 7), "UNNotificationSettings.announcementSetting")
    }
    override var timeSensitiveSetting: UNNotificationSetting {
        unasked(.init(rawValue: 1 << 8), "UNNotificationSettings.timeSensitiveSetting")
    }
    override var notificationCenterSetting: UNNotificationSetting {
        if status == .denied { nashiUnimplemented("UNNotificationSettings.notificationCenterSetting") }
        return .enabled
    }
    override var lockScreenSetting: UNNotificationSetting { nashiUnimplemented("UNNotificationSettings.lockScreenSetting") }
    override var scheduledDeliverySetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.scheduledDeliverySetting")
    }
    override var directMessagesSetting: UNNotificationSetting {
        nashiUnimplemented("UNNotificationSettings.directMessagesSetting")
    }
    override var alertStyle: UNAlertStyle { nashiUnimplemented("UNNotificationSettings.alertStyle") }
    override var showPreviewsSetting: UNShowPreviewsSetting { nashiUnimplemented("UNNotificationSettings.showPreviewsSetting") }

    override func isEqual(_ object: Any?) -> Bool {
        guard let other = object as? DecidedNotificationSettings else { return false }
        return status == other.status && options == other.options
    }

    override var hash: Int { status.rawValue }
}
